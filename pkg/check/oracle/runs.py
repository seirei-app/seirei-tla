"""Runs TLC and other checkers on folders of small models, and compares their answers.

`record.sh`, `compare.sh` and `random.sh` are the commands. ../corpus/README.md describes the cases and the answers.
"""
import argparse
import concurrent.futures
import difflib
import hashlib
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

JAR_SHA256 = "31fe0a81bb10c68f42b1a3fbfb9b3134122e866bfe6191869291b4d41a55191c"
COMMUNITY_SHA256 = "60d010f11a2711cd9848d52add7cee0493e235e6b67f00b078c594626cf48eb8"
# `IOUtils` puts every variable of the environment into the table of strings, and a model can print them. So neither TLC
# nor a checker sees anything of the computer, such as a secret.
ENVIRONMENT = {"SEIREI_TEST": "a b", "EMPTY": ""}
ARGUMENTS = ["-tool", "-workers", "1", "-noGenerateSpecTE", "-seed", "1", "-fp", "0"]
# The suffix of a recorded answer, and the option that it was recorded with.
RUNS = [("out", []), ("continue", ["-continue"])]

START = re.compile(r"^@!@!@STARTMSG (\d+):(\d+) @!@!@$")
END = re.compile(r"^@!@!@ENDMSG (\d+) @!@!@$")
# The version, the machine, the garbage collector, and when the run started and ended.
UNSTABLE = {2262, 2187, 2401, 2185, 2186}
SANY_STARTS, SANY_ENDS = 2220, 2219
TIME = re.compile(r" at \(?\d{4}-\d\d-\d\d \d\d:\d\d:\d\d\)?")
# TLC reports its progress when its main thread wakes up, which depends on time. The last report precedes the totals.
PROGRESS = re.compile(r"@!@!@STARTMSG 2200:0 @!@!@\n[^@]*@!@!@ENDMSG 2200 @!@!@\n(?!@!@!@STARTMSG 2199:)")
RATE = re.compile(r" \([\d,]+ d?s/min\)")

COUNTS, DEPTH = {2190, 2191, 2199, 2200}, {2194}
TRACE = {2121, 2122, 2217, 2218}
SUCCESS, UNSUPPORTED, TLC_BUG = 2193, 2156, 2128
# The mistakes in a configuration that some case has. A checker may say where the configuration has them.
HAS_VALUE, NO_NEXT, NO_CONSTANT = 2230, 2232, 2233
CONFIGURATION = {HAS_VALUE, NO_NEXT, NO_CONSTANT}
# The messages that show a state, as lines such as `/\\ x = 1`. A value can go on in lines with spaces at the start.
STATES = {2102, 2107, 2108, 2216, 2217}
VARIABLE = re.compile(r"^/\\ (\w+) = ")
# Inside of another message, `MP.getMessage` leaves the marks of `-tool` in the text.
INNER_START = re.compile(r"@!@!@STARTMSG \d+:0 @!@!@$")
INNER_TEXT = re.compile(r"@!@!@STARTMSG \d+:0 @!@!@\\n|\\n@!@!@ENDMSG \d+ @!@!@")
EXCEPTION = re.compile(
    r"TLC threw an unexpected exception\.\nThis was probably caused by an error in the spec or model\.\n"
    r"See the User Output or TLC Console for clues to what happened\.\nThe exception was a [\w.$]+\n: ")
METHOD = re.compile(
    r"Attempted to apply the operator overridden by the Java method(\n|\\n)[^\n]*?,\1but it produced the following error:\1")
CAST = re.compile(r"Cannot cast tlc2\.value\.impl\.\w+ to tlc2\.value\.impl\.IntValue")
NOT_A_NUMBER = re.compile(
    r"The \w+ argument of \S+ should be an integer, but instead it is:(\n|\\n)(.*?)\1line \d+, col \d+ to line \d+, col \d+ of module \w+")
CALL_STACK = re.compile(r"(\nexpressions at the following positions:)\n(?:(?!@!@!@)[^\n]*\n)*(@!@!@ENDMSG)")
FINGERPRINT_STACK = re.compile(r"(\nFingerprint Stack Trace:)\n(?:(?!Reason:)[^\n]*\n)*(Reason:)")
# What TLC says when it looks for a state without a value in its trace file, and what is true about that.
NULL_STATE = re.compile(r'Cannot read field "state" because "\w+" is null')
LOST = "A state of the behavior did not come up when the states were generated again."
OUT_OF_BOUNDS = "Index 32767 out of bounds for length 1", "A state without a value for some variable is not in the trace."
WARNING = r"@!@!@STARTMSG 2140:3 @!@!@\n[^@]*@!@!@ENDMSG 2140 @!@!@\n"
WARNINGS = re.compile(f"(?:{WARNING})+")
BUG_MESSAGE = re.compile(r"@!@!@STARTMSG 2128:1 @!@!@\n[^@]*@!@!@ENDMSG 2128 @!@!@\n")
# The violations after which `-continue` goes on, and the exit status of each.
CONTINUED = {2107: 12, 2110: 12, 2112: 13}


class Refused(Exception):
    pass


def reduced(text, folder):
    """The `-tool` output without what changes from run to run."""
    kept = []
    dropped = None
    in_sany = False
    for line in text.replace(str(folder) + os.sep, "").splitlines():
        start, end = START.match(line), END.match(line)
        if dropped is not None:
            if end and int(end[1]) == dropped:
                in_sany = dropped == SANY_STARTS
                dropped = None
        elif start and int(start[1]) in UNSTABLE | {SANY_STARTS, SANY_ENDS}:
            dropped = int(start[1])
        elif not in_sany:
            kept.append(RATE.sub("", TIME.sub("", line)))
    return PROGRESS.sub("", "".join(line + "\n" for line in kept))


def parts(answer):
    """An answer as its status and a list of (code, class, text). Printed lines have the code None."""
    *lines, last = answer.splitlines()
    done, open_messages = [], []
    for line in lines:
        start, end = START.match(line), END.match(line)
        if start:
            open_messages.append((int(start[1]), int(start[2]), []))
        elif end and open_messages:
            code, kind, text = open_messages.pop()
            done.append((code, kind, "\n".join(text)))
        elif open_messages:
            open_messages[-1][2].append(line)
        else:
            done.append((None, 0, line))
    done += [(code, kind, "\n".join(text + ["(no end)"])) for code, kind, text in open_messages]
    return last.removeprefix("status "), done


def area(part):
    code = part[0]
    for name, codes in (("output", {None}), ("counts", COUNTS), ("depth", DEPTH), ("trace", TRACE)):
        if code in codes:
            return name
    return "messages"


def refusal(answer):
    return next((text for code, kind, text in parts(answer)[1] if (code, kind) == (UNSUPPORTED, 1)), None)


def continued_past(oracle, options):
    """The statuses that fit what TLC reports as a success although `-continue` went past a violation."""
    status, messages = parts(oracle)
    if "-continue" not in options or status != "0":
        return set()
    return {str(CONTINUED[code]) for code, kind, _ in messages if kind == 1 and code in CONTINUED}


def differences(oracle, second, ignored=frozenset()):
    """A list of (area, the oracle's lines, the lines of the second command)."""
    (status, ours), (other_status, theirs) = parts(oracle), parts(second)
    ours = [part for part in ours if part[0] not in ignored]
    theirs = [part for part in theirs if part[0] not in ignored]
    found = []
    if status != other_status:
        found.append(("status", [status], [other_status]))
    for name in ("counts", "depth", "messages", "trace", "output"):
        left, right = ([shown(p) for p in side if area(p) == name] for side in (ours, theirs))
        if left != right:
            found.append((name, left, right))
    if not found and ours != theirs:
        found.append(("order", [shown(p) for p in ours], [shown(p) for p in theirs]))
    return found


def sorted_states(answer, variables):
    """The answer with the variables of each state in alphabetical order.

    TLC prints them in the order of a hash table, and a checker need not do so. `variables` is None if every state
    shows the variables. Otherwise there is an ALIAS, whose fields have an order that counts, and only a state with all
    of these variables is sorted.
    """
    *lines, last = answer.splitlines()
    sorted_lines, entries, code = [], [], None

    def flush():
        names = {VARIABLE.match(entry[0])[1] for entry in entries}
        if variables is None or names >= variables:
            entries.sort()
        sorted_lines.extend(line for entry in entries for line in entry)
        entries.clear()

    for line in lines:
        start = START.match(line)
        if start:
            code = int(start[1])
        if code in STATES and VARIABLE.match(line):
            entries.append([line])
        elif entries and line.startswith(" "):
            entries[-1].append(line)
        else:
            flush()
            sorted_lines.append(line)
    flush()
    return "\n".join([*sorted_lines, last, ""])


def unmarked(answer):
    """The answer without the marks of a message that stands inside of another message or of a string."""
    lines, depth, before = [], 0, ""
    for line in answer.splitlines():
        line = before + INNER_TEXT.sub("", line)
        before = ""
        if depth and INNER_START.search(line):
            depth += 1
            before = INNER_START.sub("", line)
        elif depth > 1 and END.match(line):
            depth -= 1
        else:
            depth += 1 if START.match(line) else -1 if END.match(line) else 0
            lines.append(line)
    return "\n".join([*lines, ""])


def in_one_order(answer):
    """The answer with warnings about several variables in alphabetical order, if they follow each other."""
    return WARNINGS.sub(lambda found: "".join(sorted(re.findall(WARNING, found[0]))), answer)


# What a checker may say in its own way: a name for the summary, and what makes both answers the same.
WORDINGS = [
    ("name of the tool", lambda answer: answer.replace("seirei-tla", "TLC")),
    ("marks of a message inside a text", unmarked),
    ("Java exception around a message", lambda answer: EXCEPTION.sub("", answer)),
    ("Java method around a message", lambda answer: METHOD.sub("", answer)),
    ("expressions around an error", lambda answer: FINGERPRINT_STACK.sub(r"\1\n\2", CALL_STACK.sub(r"\1\n\2", answer))),
    ("TLC takes a lost state for its own bug", lambda answer: BUG_MESSAGE.sub("", answer)),
    ("order of variables", in_one_order),
    ("Java class cast", lambda answer: NOT_A_NUMBER.sub("not a number", CAST.sub("not a number", answer))),
    ("null pointer at a lost state in TLC", lambda answer: NULL_STATE.sub(LOST, answer)),
    ("index out of bounds in TLC", lambda answer: answer.replace(*OUT_OF_BOUNDS)),
]


def worded_alike(oracle, second):
    """Both answers without the differences in `WORDINGS`, and the names of those that there were."""
    names = []
    for name, change in WORDINGS:
        changed = change(oracle), change(second)
        if changed != (oracle, second):
            names.append(name)
        oracle, second = changed
    return oracle, second, names


def shown(part):
    code, kind, text = part
    return text if code is None else f"{code}:{kind} {text.rstrip()}"


def rendered(status, messages):
    """The answer that `parts` takes apart."""
    lines = []
    for code, kind, text in messages:
        lines += [text] if code is None else [f"@!@!@STARTMSG {code}:{kind} @!@!@", text, f"@!@!@ENDMSG {code} @!@!@"]
    return "\n".join([*lines, f"status {status}", ""])


def reason_for_text(ours, theirs):
    """Why two messages of the same code and class may have other texts, or None."""
    if ours[:2] != theirs[:2] or ours[2] == theirs[2]:
        return None
    if ours[0] in CONFIGURATION:
        return "mistake in a configuration"
    if "tlc2.tool.FingerprintException" in ours[2]:
        return "Java exception without a text"
    return None


def with_same_texts(oracle, second):
    """The second answer with the oracle's text where `reason_for_text` has a reason, and the reasons."""
    (_, ours), (status, theirs) = parts(oracle), parts(second)
    names = [reason_for_text(left, right) for left, right in zip(ours, theirs)]
    for i, name in enumerate(names):
        if name:
            theirs[i] = ours[i]
    return rendered(status, theirs), [name for name in names if name]


def other_end(oracle, second):
    """Why the second answer may go on in another way, and how many parts come before that. Or None. No reason is one to
    report a success."""
    (status, ours), (ending, theirs) = parts(oracle), parts(second)
    if ending == "0" or any(code == SUCCESS for code, _, _ in theirs):
        return None
    if any('does not evaluate TLCGet("revision")' in text for _, _, text in theirs):
        return 'TLCGet("revision")', 0
    if any(code == NO_CONSTANT and "the postcondition" in text for code, _, text in theirs):
        return "constant POSTCONDITION", 0
    for i, (code, _, _) in enumerate(ours):
        if code == TLC_BUG and status == "1":
            return "TLC ends at a lost state", i
    return None


def explained_away(oracle, second, variables, options, ignored):
    """The differences that no named reason explains, and the names of the reasons for the others."""
    names = []
    end = other_end(oracle, second)
    if end:
        names.append(end[0])
        oracle, second = (rendered("", parts(answer)[1][:end[1]]) for answer in (oracle, second))
    oracle, second, wordings = worded_alike(oracle, second)
    names += wordings
    if differences(oracle, second, ignored):
        second, same = with_same_texts(oracle, second)
        names += same
    if not differences(oracle, second, ignored):
        return [], list(dict.fromkeys(names))
    ordered = sorted_states(oracle, variables), sorted_states(second, variables)
    if ordered != (oracle, second):
        oracle, second = ordered
        names.append("order of variables")
    found = differences(oracle, second, ignored)
    status, messages = parts(second)
    if status in continued_past(oracle, options) and not any(part[0] == SUCCESS for part in messages):
        # TLC reports a success although it found a violation, and a checker should not.
        names.append("no success after a violation")
        found = [d for d in differences(oracle, second, ignored | {SUCCESS}) if d[0] != "status"]
    return found, list(dict.fromkeys(names))


def explained(difference):
    name, left, right = difference
    lines = [line for entry in left for line in entry.split("\n")], [line for entry in right for line in entry.split("\n")]
    changed = [line for line in difflib.unified_diff(*lines, "TLC", "second command", lineterm="", n=1)][2:]
    more = [f"    ... {len(changed) - 20} more lines"] if len(changed) > 20 else []
    return "\n".join([f"  {name}"] + ["    " + line for line in changed[:20]] + more)


class Case:
    def __init__(self, config):
        self.name = config.stem
        self.config = config
        self.module = config.stem
        self.options = []
        self.has_alias = False
        self.needs_community = False
        for line in config.read_text().splitlines():
            self.has_alias |= line.startswith("ALIAS")
            if line.startswith("\\* MODULE "):
                self.module = line.split()[2]
            elif line.startswith("\\* OPTIONS "):
                self.options = line.split()[2:]
            elif line.strip() == "\\* COMMUNITY":
                self.needs_community = True


    def sorted_variables(self, folder):
        """What `sorted_states` takes."""
        if not self.has_alias:
            return None
        text = (folder / f"{self.module}.tla").read_text()
        return {name for names in re.findall(r"^VARIABLES? (.*)", text, re.MULTILINE) for name in re.findall(r"\w+", names)}


def cases_of(folder, only=""):
    found = [Case(config) for config in sorted(folder.glob("*.cfg")) if only in config.stem]
    if not found:
        raise Refused(f"{folder} has no case with `{only}` in its name")
    for case in found:
        if not (folder / f"{case.module}.tla").is_file():
            raise Refused(f"{case.config} names the module {case.module}, which is missing")
    return found


class Runner:
    """Runs commands on a copy of the models, so that no run can write into the original or read the records."""

    def __init__(self, folder, scratch, timeout):
        self.models = pathlib.Path(scratch, "models")
        self.scratch = pathlib.Path(scratch)
        self.timeout = timeout
        self.models.mkdir()
        (self.scratch / "states").mkdir()
        for suffix in ("tla", "cfg"):
            for file in folder.glob(f"*.{suffix}"):
                shutil.copy(file, self.models)

    def answer(self, command, case, options):
        states = tempfile.mkdtemp(dir=self.scratch / "states")
        words = [*command, *ARGUMENTS, "-metadir", f"{states}/run", *options, *case.options,
                 "-config", str(self.models / f"{case.name}.cfg"), str(self.models / f"{case.module}.tla")]
        try:
            run = subprocess.run(words, cwd=states, env=ENVIRONMENT, stdin=subprocess.DEVNULL, capture_output=True, timeout=self.timeout)
        except subprocess.TimeoutExpired:
            return f"status timeout after {self.timeout} s\n"
        except OSError as error:
            return f"status did not start: {error}\n"
        finally:
            shutil.rmtree(states, ignore_errors=True)
        status = run.returncode if run.returncode >= 0 else f"signal {-run.returncode}"
        return reduced(run.stdout.decode(errors="replace"), self.models) + f"status {status}\n"


def checked_jar(path, digest):
    jar = pathlib.Path(path).resolve()
    if not jar.is_file() or hashlib.sha256(jar.read_bytes()).hexdigest() != digest:
        raise Refused(f"{jar} is not the jar that made the recorded answers")
    return jar


def tlc_command(jar, scratch):
    """TLC with a JVM for each case, because it keeps its state in static fields.

    Two options save half a second for each run and change no answer. A class archive makes the JVM start faster.
    The file esc.txt turns off the execution statistics, whose DNS query delays the end of the JVM.
    """
    jar = checked_jar(jar, JAR_SHA256)
    java = os.environ.get("JAVA", "java")
    asked = subprocess.run([java, "-XshowSettings:properties", "-version"], capture_output=True, text=True)
    home = re.search(r"java\.home = (.*)", asked.stderr)
    if home:
        java = f"{home[1]}/bin/java"
    statistics = pathlib.Path(scratch, "home", ".tlaplus")
    statistics.mkdir(parents=True)
    (statistics / "esc.txt").write_text("NO_STATISTICS\n")
    temporary = pathlib.Path(scratch, "tmp")
    temporary.mkdir()
    options = ["-XX:+UseSerialGC", "-XX:CICompilerCount=1", "-XX:TieredStopAtLevel=1", "-Xmx512m",
               f"-Duser.home={scratch}/home", f"-Djava.io.tmpdir={temporary}"]
    warm = pathlib.Path(scratch, "warm")
    warm.mkdir()
    (warm / "Warm.tla").write_text(
        "---- MODULE Warm ----\nEXTENDS Integers, Sequences, FiniteSets, TLC\nVARIABLE x\nInit == x = 0\n"
        "Next == x' = (x + 1) % 4\nInvariant == x # 3\n====\n")
    (warm / "Warm.cfg").write_text("INIT Init\nNEXT Next\nINVARIANT Invariant\n")
    archive = pathlib.Path(scratch, "classes.jsa")
    subprocess.run([java, *options, f"-XX:ArchiveClassesAtExit={archive}", "-cp", str(jar), "tlc2.TLC", *ARGUMENTS,
                    "-metadir", f"{warm}/states", "-config", f"{warm}/Warm.cfg", f"{warm}/Warm.tla"],
                   cwd=warm, capture_output=True)
    if archive.is_file():
        options += [f"-XX:SharedArchiveFile={archive}", "-Xlog:cds=off", "-Xlog:cds+dynamic=off"]
    return [java, *options, "-cp", str(jar), "tlc2.TLC"]


def each(jobs, work, items):
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        return list(pool.map(work, items))


def runs_of(cases):
    return [(case, suffix, options) for case in cases for suffix, options in RUNS]


def with_community(command, jar):
    """The command of TLC with the community modules."""
    at = command.index("-cp") + 1
    return [*command[:at], f"{command[at]}{os.pathsep}{checked_jar(jar, COMMUNITY_SHA256)}", *command[at + 1:]]


def asked_tlc(runner, tlc, runs, jobs, community):
    """What TLC answers for each run. A case that does not parse, crashes or has no end is a mistake in the case."""
    needing = [case.name for case, _, _ in runs if case.needs_community]
    if needing and not community:
        raise Refused(f"{needing[0]} needs the community modules, give their jar with --community")
    extended = with_community(tlc, community) if needing else tlc
    answers = each(jobs, lambda run: runner.answer(extended if run[0].needs_community else tlc, run[0], run[2]), runs)
    for (case, suffix, _), answer in zip(runs, answers):
        status, messages = parts(answer)
        # TLC also ends with 1 when it cannot print a trace, and then says so.
        gave_up = status == "1" and any(code == TLC_BUG for code, _, _ in messages)
        if not status.isdigit() or status == "150" or (status == "1" and not gave_up):
            raise Refused(f"{case.name}.{suffix}: TLC ends with status {status}\n{answer}")
    return answers


def recorded(folder, case, suffix):
    """A case without a `.continue` has the same answer with and without the option."""
    for name in (suffix, "out"):
        file = folder / f"{case.name}.{name}"
        if file.is_file():
            return file.read_text()
    return None


def record(arguments):
    folder = pathlib.Path(arguments.folder).resolve()
    cases = cases_of(folder, arguments.only)
    with tempfile.TemporaryDirectory(prefix="check-oracle.") as scratch:
        runs = runs_of(cases)
        answers = asked_tlc(Runner(folder, scratch, arguments.timeout), tlc_command(arguments.jar, scratch), runs, arguments.jobs, arguments.community)
    files = {}
    for (case, suffix, _), answer in zip(runs, answers):
        if suffix == "out" or answer != files[f"{case.name}.out"]:
            files[f"{case.name}.{suffix}"] = answer
    present = {file.name for suffix, _ in RUNS for file in folder.glob(f"*.{suffix}") if arguments.only in file.stem}
    wrong = sorted(name for name in files.keys() | present
                   if name not in files or name not in present or (folder / name).read_text() != files[name])
    if not arguments.check:
        for name in wrong:
            if name in files:
                (folder / name).write_text(files[name])
            else:
                (folder / name).unlink()
        print(f"{len(cases)} cases, {len(files)} answers, {len(wrong)} of them changed")
        return 0
    for name in wrong:
        print(f"{name} is not what TLC answers", file=sys.stderr)
    print(f"{len(cases)} cases, {len(files)} answers, {len(wrong)} of them wrong")
    return 1 if wrong else 0


def compare(arguments):
    folder = pathlib.Path(arguments.folder).resolve()
    cases = cases_of(folder, arguments.only)
    runs = runs_of(cases)
    ignored = frozenset(int(code) for code in arguments.ignore.split(",") if code)
    with tempfile.TemporaryDirectory(prefix="check-oracle.") as scratch:
        runner = Runner(folder, scratch, arguments.timeout)
        oracle = [recorded(folder, case, suffix) for case, suffix, _ in runs]
        missing = [i for i, answer in enumerate(oracle) if answer is None]
        command = arguments.command
        if arguments.self or missing:
            tlc = tlc_command(arguments.jar, scratch)
            command = command or tlc
        for i, answer in zip(missing, asked_tlc(runner, tlc, [runs[i] for i in missing], arguments.jobs, arguments.community) if missing else []):
            oracle[i] = answer
        # The command runs in another folder.
        command = [str(pathlib.Path(word).resolve()) if os.sep in word and os.path.exists(word) else word for word in command]
        second = each(arguments.jobs, lambda run: runner.answer(command, run[0], run[2]), runs)
    totals = dict.fromkeys(("agree", "intended", "unsupported", "different"), 0)
    reasons = {}
    areas = dict.fromkeys(("status", "counts", "depth", "messages", "trace", "output", "order"), 0)
    for (case, suffix, options), expected, answer in zip(runs, oracle, second):
        name = f"{case.name} {' '.join(options + case.options)}".strip()
        if not differences(expected, answer, ignored):
            totals["agree"] += 1
            continue
        status, messages = parts(answer)
        if refusal(answer) is not None and refusal(expected) is None and status != "0":
            totals["unsupported"] += 1
            print(f"unsupported {name}: {' '.join(refusal(answer).split())}")
            continue
        variables = case.sorted_variables(folder)
        found, names = explained_away(expected, answer, variables, options, ignored)
        if not found:
            totals["intended"] += 1
            for reason in names:
                reasons[reason] = reasons.get(reason, 0) + 1
            continue
        totals["different"] += 1
        print(f"DIFFERENCE {name}")
        for difference in found:
            areas[difference[0]] += 1
            print(explained(difference))
    ignoring = f", without the messages {arguments.ignore}" if ignored else ""
    print(f"{len(runs)} runs of {len(cases)} cases{ignoring}: "
          + ", ".join(f"{count} {name}" for name, count in totals.items()))
    if totals["intended"]:
        print("intended: " + ", ".join(f"{count} {reason}" for reason, count in reasons.items() if count))
    if totals["different"]:
        print("differences in " + ", ".join(f"{name}: {count}" for name, count in areas.items() if count))
    return 1 if totals["different"] else 0


def main():
    parser = argparse.ArgumentParser(prog="runs.py")
    commands = parser.add_subparsers(required=True)
    shared = argparse.ArgumentParser(add_help=False)
    shared.add_argument("--jobs", type=int, default=3, help="runs at once (3)")
    shared.add_argument("--only", default="", metavar="TEXT", help="only the cases with TEXT in their name")
    shared.add_argument("--community", metavar="JAR", help="the jar with the community modules, for the cases that need it")
    shared.add_argument("--timeout", type=int, default=60, metavar="SECONDS", help="time limit of a run (60)")
    command = commands.add_parser("record", parents=[shared], prog="record.sh", description="Writes what TLC answers.")
    command.add_argument("--check", action="store_true", help="compare with the recorded answers and change nothing")
    command.add_argument("jar")
    command.add_argument("folder", nargs="?", default=str(pathlib.Path(__file__).parent.parent / "corpus"))
    command.set_defaults(run=record)
    command = commands.add_parser("compare", parents=[shared], prog="compare.sh",
                                  description="Compares a checker with TLC on every case of a folder.",
                                  usage="compare.sh [options] JAR FOLDER (--self | -- COMMAND [ARGUMENT]...)")
    command.add_argument("--self", action="store_true", help="compare TLC with itself")
    command.add_argument("--ignore", default="", metavar="CODE,...", help="leave out the messages with these codes")
    command.add_argument("jar")
    command.add_argument("folder")
    command.set_defaults(run=compare)
    words = sys.argv[1:]
    split = words.index("--") if "--" in words else len(words)
    arguments = parser.parse_args(words[:split])
    arguments.command = words[split + 1:]
    if arguments.run is compare and arguments.self == bool(arguments.command):
        parser.error("give either --self or a command after --")
    if arguments.run is record and arguments.command:
        parser.error("record.sh takes no command")
    if arguments.jobs < 1 or arguments.timeout < 1:
        parser.error("--jobs and --timeout must be at least 1")
    try:
        return arguments.run(arguments)
    except Refused as refused:
        print(refused, file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
