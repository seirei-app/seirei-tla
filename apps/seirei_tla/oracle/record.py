"""Records the flags, the codes and the answers of TLC that the tests of `seirei_tla` compare with. See record.sh."""
import argparse
import concurrent.futures
import difflib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "pkg" / "check" / "oracle"))
import runs  # noqa: E402

CORPUS, RECORDED = HERE.parent / "corpus", HERE.parent / "recorded"
JAVA = os.environ.get("JAVA", "java")
# A comparison of an argument with a literal, in the byte code of the argument parser.
LITERAL = re.compile(
    r"ldc(?:_w)?\s+#\d+\s+// String (-.*)\n\s+\d+: invokevirtual #\d+\s+// Method java/lang/String\.(equals|equalsIgnoreCase):")
# What the parser says for its own work. Its warnings and errors stay.
PARSER_WORK = re.compile(r"(Parsing file|Semantic processing of module|Linting of module) ")


def output_of(command):
    return subprocess.run(command, check=True, capture_output=True, text=True).stdout


def flags(jar):
    code = output_of([JAVA, "-m", "jdk.jdeps/com.sun.tools.javap.Main", "-c", "-p", "-cp", jar, "tlc2.TLC"])
    start = code.index("public boolean handleParameters(")
    found = LITERAL.findall(code[start:code.index("\n\n", start)])
    return "".join(f"{name}\t{'any case' if method == 'equalsIgnoreCase' else 'exact'}\n" for name, method in sorted(set(found)))


def codes(jar):
    return output_of([JAVA, "-cp", jar, str(HERE / "Codes.java")])


def parser_lines(text):
    """What the parser says between its two messages, without the lines about its work and without empty ones."""
    inside = re.search(r"@!@!@ENDMSG 2220 @!@!@\n(.*?)@!@!@STARTMSG 2219:", text, re.S)
    lines = inside[1].splitlines() if inside else []
    return [line for line in lines if line.strip() and not PARSER_WORK.match(line)]


def answer(tlc, case, folder):
    work = folder / case["name"]
    shutil.copytree(CORPUS, work, ignore=shutil.ignore_patterns("*.out", "*.json", "*.md"))
    (work / "tmp").mkdir()
    command = [*tlc[:-1], f"-Djava.io.tmpdir={work / 'tmp'}", tlc[-1], "-tool", "-noGenerateSpecTE", *case["arguments"]]
    run = subprocess.run(command, cwd=work, capture_output=True, text=True, timeout=100)
    if "Exception" in run.stderr:
        raise SystemExit(f"{case['name']}: TLC crashes, which is no answer:\n{run.stderr}")
    said = "".join(f"parser: {line}\n" for line in parser_lines(run.stdout))
    text = runs.reduced(run.stdout, work)
    printed = "".join(f"file: {line}\n" for line in (work / case["file"]).read_text().splitlines()) if "file" in case else ""
    return f"{said}{text}{printed}status {run.returncode}\n"


def main():
    options = argparse.ArgumentParser(prog="record.sh")
    options.add_argument("--check", action="store_true")
    options.add_argument("--jobs", type=int, default=3)
    options.add_argument("jar", metavar="TLA2TOOLS_JAR")
    given = options.parse_args()
    jar = str(pathlib.Path(given.jar).resolve())
    cases = json.loads((CORPUS / "cases.json").read_text())
    with tempfile.TemporaryDirectory(prefix="seirei-tla-record.") as folder, \
            concurrent.futures.ThreadPoolExecutor(given.jobs) as pool:
        tlc = runs.tlc_command(jar, folder)
        files = {RECORDED / "flags.tsv": flags(jar), RECORDED / "codes.tsv": codes(jar)}
        answers = pool.map(lambda case: answer(tlc, case, pathlib.Path(folder, "runs")), cases)
        files |= {CORPUS / f"{case['name']}.out": text for case, text in zip(cases, answers)}
    stale = sorted(set(CORPUS.glob("*.out")) - set(files))
    if not given.check:
        for path, text in files.items():
            path.write_text(text)
        for path in stale:
            path.unlink()
        return 0
    different = [f"{path.name}: no case" for path in stale]
    for path, text in files.items():
        old = path.read_text() if path.exists() else ""
        if old != text:
            different += [f"{path.name}:", *difflib.unified_diff(old.splitlines(), text.splitlines(), "recorded", "TLC", lineterm="", n=1)]
    print("\n".join(different) if different else f"The flags, the codes and {len(cases)} answers are those of TLC.")
    return 1 if different else 0


if __name__ == "__main__":
    sys.exit(main())
