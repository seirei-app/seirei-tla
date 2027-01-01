"""Runs TLC and other checkers on folders of small models, and compares their answers.

`record.sh`, `compare.sh` and `random.sh` are the commands. ../corpus/README.md describes the cases and the answers.
"""
import argparse
import collections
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
DURATION = re.compile(r"^(Finished checking temporal properties) in \d\d\w+( \d\d\w+)?$")

VIOLATED, COUNTEREXAMPLE, STATE, STUTTERING, BACK = 2116, 2264, 2217, 2218, 2122
# What TLC says after a counterexample that ends in stuttering, with INIT and NEXT and with a SPECIFICATION.
NO_SPECIFICATION, NO_FAIRNESS = 2257, 2259
COUNTS, DEPTH = {2190, 2191, 2199, 2200}, {2194}
TRACE = {2121, 2122, 2217, 2218}
SUCCESS, UNSUPPORTED, TLC_BUG = 2193, 2156, 2128
NOT_BOOLEAN, NESTED = 2215, 2103
# The mistakes in a configuration that some case has. A checker may say where the configuration has them.
HAS_VALUE, NO_NEXT, NO_CONSTANT = 2230, 2232, 2233
CONFIGURATION = {HAS_VALUE, NO_NEXT, NO_CONSTANT}
# A temporal formula that TLC refuses, and one that is always true. A checker may say why, and where the formula is.
UNTRANSLATABLE, TAUTOLOGY = 2213, 2253
# The messages that show a state, as lines such as `/\\ x = 1`. A value can go on in lines with spaces at the start.
STATES = {2102, 2107, 2108, 2216, 2217}
ALIAS_ERROR = "_ALIASEvalError"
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
# What a checker with another automaton for the formulas counts in its own way.
BRANCHES = re.compile(r"(?<=satisfiability problem has )\d+(?= branches\.)")
GRAPH_SIZE = re.compile(r"(?<=@!@!@\nChecking )(?:\d+ branches of )?(temporal properties for the \w+ state space with) \d+(?= total distinct states)")
OWN_COUNTS = [("number of branches", BRANCHES, "N"), ("size of the behavior graph", GRAPH_SIZE, r"\1 N")]
PARTIAL = re.compile(r"(?<=temporal properties for the )current(?= state space)")
NOT_ALLOWED = re.compile(r"State \d+ of behavior \d+ is wrong\. The specification does not allow it\.")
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
            kept.append(DURATION.sub(r"\1", RATE.sub("", TIME.sub("", line))))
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


def counted_alike(oracle, second):
    """The same for `OWN_COUNTS`."""
    names = []
    for name, pattern, same in OWN_COUNTS:
        left, right = ([found[0] for found in pattern.finditer(answer)] for answer in (oracle, second))
        if left != right:
            names.append(name)
            oracle, second = pattern.sub(same, oracle), pattern.sub(same, second)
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


class Counterexample:
    """A violation of temporal properties in the messages of an answer, which are `messages[start:end]`."""

    def __init__(self, messages, start):
        self.start = start
        text = " ".join(messages[start][2].split())
        found = re.fullmatch(r"Temporal propert(?:y|ies) (.*) (?:was|were) violated\.", text)
        self.names = re.split(r", and | and |, ", found[1]) if found else []
        codes = [code for code, _, _ in messages] + [None]
        at = start + 1
        self.complete = codes[at] == COUNTEREXAMPLE
        at += self.complete
        self.states = []
        while codes[at] == STATE:
            self.states.append(self.state(messages[at][2]))
            at += 1
        # None for a finite beginning that no behavior can go on from.
        self.ending = (codes[at], messages[at][2].strip()) if codes[at] in (STUTTERING, BACK) else None
        at += self.ending is not None
        self.warnings = at
        while codes[at] in (NO_SPECIFICATION, NO_FAIRNESS):
            at += 1
        self.end = at

    @staticmethod
    def state(text):
        """The number, the action, and the value of each field. A value can go on in lines with spaces at the start."""
        head, *lines = text.strip("\n").split("\n")
        number, _, action = head.partition(": ")
        fields = {}
        name = None
        for line in lines:
            field = re.match(r"(?:/\\ )?(\w+) = (.*)", line)
            if field and not line.startswith(" "):
                name = field[1]
                fields[name] = field[2]
            elif name:
                fields[name] += "\n" + line
        return number, action, fields

    @property
    def stutters(self):
        return self.ending is not None and self.ending[0] == STUTTERING

    @property
    def back_to(self):
        """The number of the state that the last one goes back to, or None."""
        found = re.fullmatch(r"(\d+): Back to state: <.*>", self.ending[1]) if self.ending and not self.stutters else None
        return int(found[1]) if found else None

    def well_formed(self):
        """Whether it has states with the right numbers and an ending that fits them. Not whether they are right."""
        count = len(self.states)
        numbered = all(number == str(i) and (action == "<Initial predicate>") == (i == 1)
                       for i, (number, action, _) in enumerate(self.states, 1))
        ends = (self.ending is None or self.ending == (STUTTERING, f"{count + 1}: Stuttering")
                or self.back_to in range(1, count + 1))
        return self.complete and bool(self.names) and count > 0 and numbered and ends


def counterexample(messages):
    start = next((i for i, (code, kind, _) in enumerate(messages) if (code, kind) == (VIOLATED, 1)), None)
    return None if start is None else Counterexample(messages, start)


def same_with_continue(answer):
    """Whether TLC gives this answer with `-continue` too, because it had nothing to go on after."""
    messages = parts(answer)[1]
    found = counterexample(messages)
    return ({code for code, kind, _ in messages if kind == 1} <= {VIOLATED, COUNTEREXAMPLE}
            and (found is None or found.ending is not None))


def in_order(names, all_names):
    rest = iter(all_names)
    return all(name in rest for name in names)


def with_same_counterexample(oracle, second, case, one_branch):
    """The second answer with the counterexample of the oracle, if it has another one that fits the configuration.

    Only the form is checked here. `lassos.py` lets TLC judge the states, the ending and the names.
    """
    (_, ours), (status, theirs) = parts(oracle), parts(second)
    left, right = counterexample(ours), counterexample(theirs)
    if left is None or right is None or (left.states, left.ending) == (right.states, right.ending):
        return None
    shown, first = (set(lasso.states[0][2]) if lasso.states else set() for lasso in (left, right))
    differs = "-difftrace" in case.options
    if not (left.well_formed() and right.well_formed()
            and (left.ending is None) == (right.ending is None)
            and in_order(right.names, case.properties)
            and shown == first and all(set(fields) == shown or differs and set(fields) < shown or ALIAS_ERROR in fields
                                       for _, _, fields in right.states)):
        return None
    ours_warn, theirs_warn = ([code for code, _, _ in side[lasso.warnings:lasso.end]] for side, lasso in ((ours, left), (theirs, right)))
    # The warning is about stuttering. TLC decides for each branch of the formula whether it gives it.
    free = left.stutters != right.stutters or not one_branch
    allowed = [NO_FAIRNESS if case.has_specification else NO_SPECIFICATION]
    if ours_warn != theirs_warn and not (free and (not theirs_warn or right.stutters and theirs_warn == allowed)):
        return None
    return rendered(status, theirs[:right.start] + ours[left.start:left.end] + theirs[right.end:])


def without_verdict_on_tlc(oracle, second, options):
    """The second answer without the message that the specification does not allow a behavior, or None. `--verify-trace`
    gives it. If TLC reports the same behavior, then TLC is wrong too: it takes `TLCGet("level")` for 1 in a bound where
    it splits the next-state relation."""
    (status, ours), (other_status, theirs) = parts(oracle), parts(second)
    if other_status != "255" or counterexample(ours) or [p for p in ours if area(p) == "trace"] != [p for p in theirs if area(p) == "trace"]:
        return None
    rest = [part for part in theirs if not (part[:2] == (1000, 1) and NOT_ALLOWED.fullmatch(part[2].strip()))]
    return rendered(next(iter(continued_past(oracle, options)), status), rest) if len(rest) < len(theirs) else None


def without_early_exit(oracle, second):
    """The second answer with TLC's word for the state space, or None. After `TLCSet("exit", TRUE)` TLC calls it complete
    although states are left on the queue, and a checker should not."""
    left = [re.search(r"(\d+) states left on queue", text) for code, _, text in parts(second)[1] if code == 2199]
    if not PARTIAL.search(second) or not left or left[-1][1] == "0" or not PARTIAL.sub("complete", second).count(
            "for the complete state space") == oracle.count("for the complete state space"):
        return None
    return PARTIAL.sub("complete", second)


def without_crash(oracle, second, options):
    """TLC's answer as it would be if `-continue` did not make it crash after a finite beginning that violates a
    property, or None. The crash adds an exception, the behavior without its last state, and the degrees of the states.
    After a deadlock in the same state TLC finds that one again, and it still decides the status."""
    (status, ours), (other_status, theirs) = parts(oracle), parts(second)
    found = counterexample(ours)
    if ("-continue" not in options or (status, other_status) not in (("255", "12"), ("11", "11")) or found is None or found.ending is not None
            or any(code == SUCCESS for code, _, _ in theirs)):
        return None
    start = next((i for i in range(found.end, len(ours)) if "InvariantViolatedException" in ours[i][2]), None)
    if start is None:
        return None
    rest = [part for part in ours[start + 1:] if part[0] in COUNTS | DEPTH]
    return rendered(other_status, ours[:start] + rest)


def only_repeats_prints(oracle, second):
    """Whether both print the same lines, but not as often or not at the same places."""
    left, right = ({text for code, _, text in parts(answer)[1] if code is None} for answer in (oracle, second))
    return left == right and any(name in ("output", "order") for name, _, _ in differences(oracle, second))


def without_prints(answer):
    status, messages = parts(answer)
    return rendered(status, [part for part in messages if part[0] is not None])


def reason_for_text(ours, theirs):
    """Why two messages of the same code and class may have other texts, or None."""
    if ours[:2] != theirs[:2] or ours[2] == theirs[2]:
        return None
    if ours[0] in CONFIGURATION:
        return "mistake in a configuration"
    if ours[0] in (UNTRANSLATABLE, TAUTOLOGY):
        return "temporal formula that is refused"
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
    if ending == status == "255" and [(code, kind) for code, kind, _ in ours] in ([(1000, 1)], [(NOT_BOOLEAN, 1)]):
        # TLC evaluates a part of a predicate without variables before it starts, and a checker when it needs the value.
        if any(code == NESTED for code, _, _ in theirs):
            return "constant part of a predicate without a value", 0
    for i, (code, _, _) in enumerate(ours):
        if code == TLC_BUG and status == "1":
            return "TLC ends at a lost state", i
    return None


def explained_away(oracle, second, case, folder, options, ignored):
    """The differences that no named reason explains, and the names of the reasons for the others."""
    names = []
    variables = case.sorted_variables(folder)
    uncrashed = without_crash(oracle, second, options)
    if uncrashed:
        names.append("TLC crashes after a finite violation")
        oracle = uncrashed
    end = other_end(oracle, second)
    if end:
        names.append(end[0])
        oracle, second = (rendered("", parts(answer)[1][:end[1]]) for answer in (oracle, second))
    unjudged = without_verdict_on_tlc(oracle, second, options)
    if unjudged:
        names.append("behavior of TLC that the specification does not allow")
        second = unjudged
    exited = without_early_exit(oracle, second)
    if exited:
        names.append("part of the state space after an exit")
        second = exited
    one_branch = BRANCHES.findall(oracle) == ["1"]
    oracle, second, wordings = worded_alike(oracle, second)
    oracle, second, counts = counted_alike(oracle, second)
    names += wordings + counts
    replaced = with_same_counterexample(oracle, second, case, one_branch)
    if replaced:
        names.append("another counterexample")
        second = replaced
    if case.property_prints(folder) and only_repeats_prints(oracle, second):
        names.append("how often a property prints")
        oracle, second = without_prints(oracle), without_prints(second)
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
        self.has_specification = False
        self.properties = []
        for line in config.read_text().splitlines():
            self.has_specification |= line.startswith("SPECIFICATION")
            if line.startswith("PROPERT"):
                self.properties += line.split()[1:]
            self.has_alias |= line.startswith("ALIAS")
            if line.startswith("\\* MODULE "):
                self.module = line.split()[2]
            elif line.startswith("\\* OPTIONS "):
                self.options = line.split()[2:]

    def sorted_variables(self, folder):
        """What `sorted_states` takes."""
        if not self.has_alias:
            return None
        text = (folder / f"{self.module}.tla").read_text()
        return {name for names in re.findall(r"^VARIABLES? (.*)", text, re.MULTILINE) for name in re.findall(r"\w+", names)}


    def property_prints(self, folder):
        """Whether the definition of a property has a `Print` or `PrintT` of its own."""
        text = (folder / f"{self.module}.tla").read_text()
        return any(re.search(rf"^{re.escape(name)} == .*\bPrintT?\(", text, re.MULTILINE) for name in self.properties)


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
        return answer_of(command, self.models, case.name, case.module, [*options, *case.options], self.timeout, self.scratch / "states")


def answer_of(command, models, config, module, options, timeout, scratch):
    """What a command says about a configuration and a module in the folder `models`."""
    states = tempfile.mkdtemp(dir=scratch)
    words = [*command, *ARGUMENTS, "-metadir", f"{states}/run", *options,
             "-config", str(models / f"{config}.cfg"), str(models / f"{module}.tla")]
    try:
        run = subprocess.run(words, cwd=states, stdin=subprocess.DEVNULL, capture_output=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        return f"status timeout after {timeout} s\n"
    except OSError as error:
        return f"status did not start: {error}\n"
    finally:
        shutil.rmtree(states, ignore_errors=True)
    status = run.returncode if run.returncode >= 0 else f"signal {-run.returncode}"
    return reduced(run.stdout.decode(errors="replace"), models) + f"status {status}\n"


def tlc_command(jar, scratch):
    """TLC with a JVM for each case, because it keeps its state in static fields.

    Two options save half a second for each run and change no answer. A class archive makes the JVM start faster.
    The file esc.txt turns off the execution statistics, whose DNS query delays the end of the JVM.
    """
    jar = pathlib.Path(jar).resolve()
    if not jar.is_file() or hashlib.sha256(jar.read_bytes()).hexdigest() != JAR_SHA256:
        raise Refused(f"{jar} is not the jar that made the recorded answers")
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


def resolved(command):
    """The command with full paths, because it runs in another folder."""
    return [str(pathlib.Path(word).resolve()) if os.sep in word and os.path.exists(word) else word for word in command]


def each(jobs, work, items):
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        return list(pool.map(work, items))


def runs_of(cases):
    return [(case, suffix, options) for case in cases for suffix, options in RUNS]


def asked_tlc(runner, tlc, runs, jobs):
    """What TLC answers for each run. A case that does not parse, crashes or has no end is a mistake in the case."""
    answers = each(jobs, lambda run: runner.answer(tlc, run[0], run[2]), runs)
    for (case, suffix, _), answer in zip(runs, answers):
        status, messages = parts(answer)
        # TLC also ends with 1 when it cannot print a trace, and then says so.
        gave_up = status == "1" and any(code == TLC_BUG for code, _, _ in messages)
        if not status.isdigit() or status == "150" or (status == "1" and not gave_up):
            raise Refused(f"{case.name}.{suffix}: TLC ends with status {status}\n{answer}")
    return answers


def asked_twice(runner, tlc, cases, jobs):
    """What TLC answers by name and suffix. The second run is left out where it says the same."""
    answers = {}
    for suffix, options in RUNS:
        known = {case.name: answers.get((case.name, "out")) for case in cases}
        again = [(case, suffix, options) for case in cases if known[case.name] is None or not same_with_continue(known[case.name])]
        answers |= {(name, suffix): answer for name, answer in known.items()}
        answers |= {(case.name, suffix): answer for (case, _, _), answer in zip(again, asked_tlc(runner, tlc, again, jobs))}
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
        answers = asked_tlc(Runner(folder, scratch, arguments.timeout), tlc_command(arguments.jar, scratch), runs, arguments.jobs)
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
        missing = [case for case, suffix, _ in runs if suffix == "out" and recorded(folder, case, suffix) is None]
        command = arguments.command
        if arguments.self or missing:
            tlc = tlc_command(arguments.jar, scratch)
            command = command or tlc
        if missing:
            asked = asked_twice(runner, tlc, missing, arguments.jobs)
            oracle = [asked.get((case.name, suffix), answer) for (case, suffix, _), answer in zip(runs, oracle)]
        second = each(arguments.jobs, lambda run: runner.answer(resolved(command), run[0], run[2]), runs)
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
        found, names = explained_away(expected, answer, case, folder, options, ignored)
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
    statuses = collections.Counter(parts(answer)[0] for answer in oracle)
    print("TLC ends with " + ", ".join(f"{status}: {count}" for status, count in sorted(statuses.items())))
    if totals["intended"]:
        print("intended: " + ", ".join(f"{count} {reason}" for reason, count in reasons.items() if count))
    if totals["different"]:
        print("differences in " + ", ".join(f"{name}: {count}" for name, count in areas.items() if count))
    return 1 if totals["different"] else 0


def add_shared_options(parser):
    parser.add_argument("--jobs", type=int, default=3, help="runs at once (3)")
    parser.add_argument("--only", default="", metavar="TEXT", help="only the cases with TEXT in their name")
    parser.add_argument("--timeout", type=int, default=60, metavar="SECONDS", help="time limit of a run (60)")


def parsed(parser, words):
    """The arguments, with the words after `--` as `command`."""
    split = words.index("--") if "--" in words else len(words)
    arguments = parser.parse_args(words[:split])
    arguments.command = words[split + 1:]
    if arguments.jobs < 1 or arguments.timeout < 1:
        parser.error("--jobs and --timeout must be at least 1")
    return arguments


def main():
    parser = argparse.ArgumentParser(prog="runs.py")
    commands = parser.add_subparsers(required=True)
    shared = argparse.ArgumentParser(add_help=False)
    add_shared_options(shared)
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
    arguments = parsed(parser, sys.argv[1:])
    if arguments.run is compare and arguments.self == bool(arguments.command):
        parser.error("give either --self or a command after --")
    if arguments.run is record and arguments.command:
        parser.error("record.sh takes no command")
    try:
        return arguments.run(arguments)
    except Refused as refused:
        print(refused, file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
