"""Lets TLC judge the counterexamples that a checker reports for temporal properties.

`lassos.sh` is the command. For each counterexample it writes a module `Judge` that extends the module of the case. Its
specification has one behavior, the reported one. TLC checks two things about it:

1. It is a behavior of the specification of the case. That includes the fairness and every other temporal conjunct, the
   constraints, and the names of the actions.
2. It violates exactly the properties that were reported.

A finite beginning without an ending stands for the behavior that stutters after it, as in TLC.
"""
import argparse
import pathlib
import re
import shutil
import sys
import tempfile

import runs

COMMENT = re.compile(r"\\\*[^\n]*|\(\*.*?\*\)", re.DOTALL)
KEYWORD = re.compile(
    r"\b(CONSTANTS?|INIT|NEXT|SPECIFICATION|INVARIANTS?|PROPERT(?:Y|IES)|CONSTRAINTS?|ACTION_CONSTRAINTS?|SYMMETRY|VIEW|ALIAS"
    r"|POSTCONDITION|CHECK_DEADLOCK|_\w+)\b")
DISTINCT = re.compile(r"(\d+) distinct states? found")
# The violations of an invariant, of a property of the initial states, and of an action property.
SAFETY = {2107, 2108, 2110, 2112}


class Configuration:
    """The parts of a configuration file, by keyword in the singular."""

    def __init__(self, text):
        words = KEYWORD.split(COMMENT.sub("", text))
        self.parts = {}
        for keyword, body in zip(words[1::2], words[2::2]):
            single = "PROPERTY" if keyword == "PROPERTIES" else keyword.removesuffix("S")
            self.parts.setdefault(single, []).append(body)

    def names(self, keyword):
        return [name for body in self.parts.get(keyword, []) for name in body.split()]

    def constants(self):
        return "".join(f"CONSTANT{body.rstrip()}\n" for body in self.parts.get("CONSTANT", []))


def judge_module(module, text, configuration, lasso):
    """The module that follows the counterexample, and the names of what its first run checks."""
    variables = list(lasso.states[0][2])
    tuple_of = f"<<{', '.join(variables)}>>"
    values = [{name: " ".join(value.split("\n")) for name, value in fields.items()} for _, _, fields in lasso.states]
    actions = [action for _, action, _ in lasso.states[1:]]
    targets = list(range(2, len(values) + 1))
    if lasso.back_to:
        targets.append(lasso.back_to)
        actions.append(lasso.ending[1].partition("Back to state: ")[2])
    lines = ["---- MODULE Judge ----", f"EXTENDS {module}, Integers, Sequences, TLC", "VARIABLE judgeAt", ""]
    lines.append("JudgeInit == judgeAt = 1" + "".join(f" /\\ {name} = ({value})" for name, value in values[0].items()))
    lines.append("JudgeNext ==")
    for at, target in enumerate(targets, 1):
        lines.append(f"  \\/ judgeAt = {at} /\\ judgeAt' = {target}"
                     + "".join(f" /\\ {name}' = ({value})" for name, value in values[target - 1].items()))
    if not targets:
        lines.append("  FALSE /\\ UNCHANGED <<judgeAt, " + tuple_of[2:])
    everything = "<<judgeAt, " + tuple_of[2:]
    lines.append(f"JudgeSpec == JudgeInit /\\ [][JudgeNext]_{everything} /\\ WF_{everything}(JudgeNext)")
    checked = configuration.names("SPECIFICATION")
    if not checked:
        init, = configuration.names("INIT")
        next_state, = configuration.names("NEXT")
        lines.append(f"JudgeOriginal == {init} /\\ [][{next_state}]_{tuple_of}")
        checked = ["JudgeOriginal"]
    for i, name in enumerate(configuration.names("ACTION_CONSTRAINT"), 1):
        lines.append(f"JudgeConstraint{i} == [][{name}]_{tuple_of}")
        checked.append(f"JudgeConstraint{i}")
    defined = set(re.findall(r"^(\w+) ==", text, re.MULTILINE))
    named = [(at, re.match(r"<(\w+) line ", action)) for at, action in enumerate(actions, 1)]
    steps = [f"(judgeAt = {at} => {name[1]})" for at, name in named if name and name[1] in defined]
    if steps:
        lines.append("JudgeActions == [][" + " /\\ ".join(steps) + f"]_{tuple_of}")
        checked.append("JudgeActions")
    return "\n".join([*lines, "====", ""]), checked


def said(messages):
    """The first error, on one line."""
    return next((" ".join(text.split())[:300] for _, kind, text in messages if kind == 1), "no error")


class Judge:
    def __init__(self, folder, scratch, tlc, timeout):
        self.folder = folder
        self.scratch = pathlib.Path(scratch, "judges")
        self.scratch.mkdir()
        self.tlc = tlc
        self.timeout = timeout

    def complaints(self, case, lasso):
        """What is wrong with a counterexample."""
        if not lasso.well_formed():
            return ["its states, its ending or its names do not have the form that TLC gives them"]
        models = pathlib.Path(tempfile.mkdtemp(dir=self.scratch))
        try:
            return self.judged(models, case, lasso)
        finally:
            shutil.rmtree(models)

    def judged(self, models, case, lasso):
        for file in self.folder.glob("*.tla"):
            shutil.copy(file, models)
        configuration = Configuration(case.config.read_text())
        text = (self.folder / f"{case.module}.tla").read_text()
        module, checked = judge_module(case.module, text, configuration, lasso)
        (models / "Judge.tla").write_text(module)
        shared = f"SPECIFICATION JudgeSpec\n{configuration.constants()}CHECK_DEADLOCK FALSE\n"
        constraints = "".join(f"INVARIANT {name}\n" for name in configuration.names("CONSTRAINT"))
        return (self.not_a_behavior(models, shared + constraints, checked, len(lasso.states))
                + self.other_violations(models, shared, configuration.names("PROPERTY"), lasso))

    def answer(self, models, config, options):
        (models / "Judge.cfg").write_text(config)
        return runs.parts(runs.answer_of(self.tlc, models, "Judge", "Judge", options, self.timeout, models))

    def not_a_behavior(self, models, shared, checked, count):
        status, messages = self.answer(models, shared + f"PROPERTY {' '.join(checked)}\n", [])
        if status != "0":
            return [f"the specification does not allow it, status {status}: {said(messages)}"]
        # An operator such as `TLCSet("exit", TRUE)` could have ended the run.
        found = [DISTINCT.search(text) for code, _, text in messages if code == 2199]
        if not found or int(found[0][1]) != count:
            return ["TLC did not get to its end"]
        return []

    def other_violations(self, models, shared, properties, lasso):
        # With `-continue`, a property that also has an invariant or an action in it does not end the run.
        status, messages = self.answer(models, shared + f"PROPERTY {' '.join(properties)}\n", ["-continue"])
        found = runs.counterexample(messages)
        if found is None and (status != "0" or any(code not in SAFETY for code, kind, _ in messages if kind == 1)):
            return [f"TLC cannot evaluate the properties on it, status {status}: {said(messages)}"]
        names = found.names if found else []
        if names != lasso.names:
            return [f"it violates {', '.join(names) or 'no property'}, and the report names {', '.join(lasso.names)}"]
        return []


def without_alias(folder, target):
    """A copy of the cases whose states show the variables, and all of them."""
    shutil.copytree(folder, target, ignore=lambda _, names: [name for name in names if not name.endswith((".tla", ".cfg"))])
    for config in target.glob("*.cfg"):
        lines = config.read_text().splitlines()
        kept = [line.replace("-difftrace", "") for line in lines if not line.startswith("ALIAS")]
        config.write_text("\n".join([*kept, ""]))


def reported(runner, command, case):
    """The counterexamples to temporal properties, with the option of the run, or None for a run without an answer."""
    found = []
    for _, options in runs.RUNS:
        answer = runner.answer(command, case, options)
        status, messages = runs.parts(answer)
        lasso = runs.counterexample(messages)
        if lasso:
            found.append((options, lasso))
        elif not status.isdigit():
            found.append((options, None))
        if runs.same_with_continue(answer):
            break
    return found


def main():
    parser = argparse.ArgumentParser(prog="lassos.sh", usage="lassos.sh [options] JAR FOLDER (--self | -- COMMAND [ARGUMENT]...)",
                                     description="Lets TLC judge the counterexamples of a checker.")
    runs.add_shared_options(parser)
    parser.add_argument("--self", action="store_true", help="judge the counterexamples of TLC itself")
    parser.add_argument("jar")
    parser.add_argument("folder")
    arguments = runs.parsed(parser, sys.argv[1:])
    if arguments.self == bool(arguments.command):
        parser.error("give either --self or a command after --")
    try:
        return judge_all(arguments)
    except runs.Refused as refused:
        print(refused, file=sys.stderr)
        return 2


def judge_all(arguments):
    with tempfile.TemporaryDirectory(prefix="check-lassos.") as scratch:
        folder = pathlib.Path(scratch, "cases")
        without_alias(pathlib.Path(arguments.folder).resolve(), folder)
        cases = [case for case in runs.cases_of(folder, arguments.only) if case.properties]
        tlc = runs.tlc_command(arguments.jar, scratch)
        command = runs.resolved(arguments.command) or tlc
        runner = runs.Runner(folder, scratch, arguments.timeout)
        found = runs.each(arguments.jobs, lambda case: reported(runner, command, case), cases)
        lassos = [(case, options, lasso) for case, several in zip(cases, found) for options, lasso in several]
        judge = Judge(folder, scratch, tlc, arguments.timeout)
        verdicts = runs.each(arguments.jobs, lambda item: judge.complaints(item[0], item[2]) if item[2] else ["no answer"], lassos)
    for (case, options, _), complaints in zip(lassos, verdicts):
        for complaint in complaints:
            print(f"REJECTED {' '.join([case.name, *options])}: {complaint}")
    endings = [0 if lasso is None else (1 if lasso.ending is None else 2 if lasso.stutters else 3) for _, _, lasso in lassos]
    rejected = sum(bool(complaints) for complaints in verdicts)
    print(f"{len(lassos)} counterexamples in {len(cases)} cases with a property: {len(lassos) - rejected} accepted, {rejected} rejected"
          f" ({endings.count(1)} finite, {endings.count(2)} stutter, {endings.count(3)} go back)")
    # Without a counterexample nothing was judged.
    return 0 if lassos and not rejected else 1


if __name__ == "__main__":
    sys.exit(main())
