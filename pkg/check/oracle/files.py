"""Records what TLC answers for the cases in ../files/cases.py, with the files that it writes.

A case `NAME` gets `NAME.cfg`, which also holds its arguments, `NAME.out` with the reduced `-tool` output, and each file that
the run wrote, as `NAME` with the ending of the file. ../files/README.md describes them.
"""
import argparse
import pathlib
import re
import runpy
import shutil
import subprocess
import sys
import tempfile

import runs

FOLDER = pathlib.Path(__file__).resolve().parent.parent / "files"
# What a run can write, and the ending of the record.
WRITTEN = {"states.dump": "dump", "states.dot": "dot", "states_snapshot.dot": "snapshot.dot", "trace.json": "json",
           "trace.bin": "bin", "new/trace.json": "json", "other/trace.bin": "bin"}


# TLC puts the time of day into the names that it makes up for a formula of the command line.
MADE_UP = re.compile(r"(__Debugger(?:Expr|Module)__)\d+")


def config_of(case):
    (module, settings), arguments = case
    lines = [f"\\* MODULE {module}\n"] + [f"\\* ARGUMENT {argument}\n" for argument in arguments]
    return "".join(lines) + settings


def needs(case):
    return {argument[1:].split(".")[0] for argument in case[1] if argument.startswith("@")}


def answer(command, name, case, made, scratch):
    """The records for one case, as bytes by file name. `made` has those of the cases that it needs."""
    (module, _), arguments = case
    folder = pathlib.Path(tempfile.mkdtemp(prefix=f"{name}.", dir=scratch))
    for file in [*FOLDER.glob("*.tla"), *FOLDER.glob("*.json"), *FOLDER.glob("Ours*.bin")]:
        if not (FOLDER / f"{file.stem}.cfg").exists():
            shutil.copy(file, folder)
    (folder / f"{name}.cfg").write_text(config_of(case))
    plain = []
    for argument in arguments:
        if argument.startswith("@"):
            argument = argument[1:]
            (folder / argument).write_bytes(made[argument])
        plain.append(argument)
    run = subprocess.run([*command, "-metadir", f"{scratch}/{name}.states", *plain, "-config", f"{name}.cfg", f"{module}.tla"],
                         cwd=folder, capture_output=True, text=True, timeout=60)
    found = {f"{name}.cfg": config_of(case).encode()}
    for written, ending in WRITTEN.items():
        if (folder / written).is_file():
            found[f"{name}.{ending}"] = (folder / written).read_bytes()
    told = MADE_UP.sub(r"\g<1>0", runs.reduced(run.stdout, folder))
    found[f"{name}.out"] = (told + f"status {run.returncode}\n").encode()
    return found


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("--only", default="")
    parser.add_argument("jar")
    asked = parser.parse_args()
    cases = runpy.run_path(str(FOLDER / "cases.py"))["CASES"]
    wanted = {name for name in cases if asked.only in name}
    wanted |= {other for name in wanted for other in needs(cases[name])}
    made = {}
    with tempfile.TemporaryDirectory(prefix="files-oracle.") as scratch:
        command = [*runs.tlc_command(asked.jar, scratch), *runs.ARGUMENTS]
        for round_of in ({name for name in wanted if not needs(cases[name])}, {name for name in wanted if needs(cases[name])}):
            names = sorted(round_of)
            for found in runs.each(asked.jobs, lambda name: answer(command, name, cases[name], made, scratch), names):
                made.update(found)
    present = {file.name for name in wanted for file in FOLDER.glob(f"{name}.*")}
    if not asked.only:
        present |= {file.name for ending in ("cfg", "out", "dump", "dot", "bin") for file in FOLDER.glob(f"*.{ending}")
                    if not file.name.startswith("Ours")}
    wrong = sorted(name for name in made.keys() | present
                   if name not in made or not (FOLDER / name).is_file() or not same(made[name], (FOLDER / name).read_bytes(), name))
    for name in wrong:
        if asked.check:
            print(f"{name} is not what TLC answers", file=sys.stderr)
        elif name in made:
            (FOLDER / name).write_bytes(made[name])
        else:
            (FOLDER / name).unlink()
    print(f"{len(wanted)} cases, {len(made)} files, {len(wrong)} of them {'wrong' if asked.check else 'changed'}")
    return 1 if asked.check and wrong else 0


def same(one, other, name):
    """TLC numbers the strings of its format in an order that can depend on the run, so only the readable files are compared."""
    return one == other or name.endswith(".bin")


if __name__ == "__main__":
    sys.exit(main())
