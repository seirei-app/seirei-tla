"""Records the trace exploration specifications of TLC. The README beside this file describes the files."""
import argparse
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

FOLDER = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(FOLDER.parents[2] / "pkg" / "check" / "oracle"))
import runs  # noqa: E402

DATE = re.compile(r"\\\* Generated on .*\Z")


def copied(scratch, name):
    folder = pathlib.Path(tempfile.mkdtemp(prefix=f"{name}.", dir=scratch))
    for file in [*FOLDER.glob("*.tla"), *FOLDER.glob("*.cfg")]:
        shutil.copy(file, folder)
    return folder


def module_of(name):
    return re.match(r"[A-Z][a-z]+", name)[0]


def theirs(command, scratch, name):
    """What TLC writes for a case, or nothing."""
    folder = copied(scratch, name)
    made = folder / f"{name}_TTrace.tla"
    # The copy of ours must not pass for one of TLC.
    made.write_text("")
    subprocess.run([*command, *runs.ARGUMENTS[:3], "-seed", "1", "-fp", "0", "-metadir", f"{scratch}/{name}.states", "-generateSpecTE",
                    "-teSpecOutDir", made.name, "-config", f"{name}.cfg", f"{module_of(name)}.tla"],
                   cwd=folder, capture_output=True, text=True, timeout=60)
    text = DATE.sub("", made.read_text())
    return {f"{name}.theirs": text.encode()} if text else {}


def checked(command, scratch, name):
    """What TLC answers for the specification that we write."""
    folder = copied(scratch, name)
    run = subprocess.run([*command, *runs.ARGUMENTS, "-metadir", f"{scratch}/{name}.ours", "-config", f"{name}_TTrace.tla",
                          f"{name}_TTrace.tla"],
                         cwd=folder, capture_output=True, text=True, timeout=60)
    return {f"{name}.out": (runs.reduced(run.stdout, folder) + f"status {run.returncode}\n").encode()}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("jar")
    asked = parser.parse_args()
    names = sorted(file.stem for file in FOLDER.glob("*.cfg"))
    ours = [name for name in names if (FOLDER / f"{name}_TTrace.tla").is_file()]
    made = {}
    with tempfile.TemporaryDirectory(prefix="trace-spec-oracle.") as scratch:
        command = runs.tlc_command(asked.jar, scratch)
        for found in runs.each(asked.jobs, lambda name: theirs(command, scratch, name), names):
            made.update(found)
        for found in runs.each(asked.jobs, lambda name: checked(command, scratch, name), ours):
            made.update(found)
    present = {file.name for ending in ("theirs", "out") for file in FOLDER.glob(f"*.{ending}")}
    wrong = sorted(name for name in made.keys() | present
                   if name not in made or not (FOLDER / name).is_file() or (FOLDER / name).read_bytes() != made[name])
    for name in wrong:
        if asked.check:
            print(f"{name} is not what TLC gives", file=sys.stderr)
        elif name in made:
            (FOLDER / name).write_bytes(made[name])
        else:
            (FOLDER / name).unlink()
    print(f"{len(names)} cases, {len(made)} files, {len(wrong)} of them {'wrong' if asked.check else 'changed'}")
    return 1 if asked.check and wrong else 0


if __name__ == "__main__":
    sys.exit(main())
