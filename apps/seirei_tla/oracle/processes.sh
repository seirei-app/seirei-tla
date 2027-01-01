#!/bin/sh
# Checks what only a real process shows: a trap, a stack overflow, signals, a parent that is killed, the standard input
# and output, and that the times of the phases add up to the time that the whole process takes. It needs no TLC.
# Usage: processes.sh SEIREI_TLA
set -eu
program=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
work=$(mktemp -d "${TMPDIR:-/tmp}/seirei-tla-processes.XXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir states
failed=0

ok() { echo "ok: $1"; }
wrong() { echo "FAILED: $1" >&2; failed=1; }
# Usage: expect TITLE COMMAND..., where the command has to succeed.
expect() { title=$1; shift; if "$@"; then ok "$title"; else wrong "$title"; fi; }
empty() { [ -z "$(ls -A "$1")" ]; }
now() { date +%s%N; }

# `Slow` runs for longer than a second, and `Endless` until it is stopped.
for name in Slow Endless; do
  if [ $name = Slow ]; then bound=${SLOW_STATES:-60000}; else bound=2000000000; fi
  cat > $name.tla <<MODULE
---- MODULE $name ----
EXTENDS Integers
VARIABLES x, y
Init == x = 0 /\\ y = 0
Next == x < $bound /\\ x' = x + 1 /\\ y' \\in {(y + i) % 7 : i \\in 0..2}
====
MODULE
  printf 'INIT Init\nNEXT Next\nCHECK_DEADLOCK FALSE\n' > $name.cfg
done

# The variable is only for this script.
for fault in trap overflow; do
  for format in text tool json; do
    status=0
    SEIREI_TLA_FAULT_FOR_TEST=$fault "$program" check --format $format -metadir states Endless > out 2> err || status=$?
    expect "$fault, $format: status 255" [ "$status" -eq 255 ]
    expect "$fault, $format: an internal error" grep -q 'This is an internal error of seirei-tla' out
    expect "$fault, $format: no states stay" empty states
    case $format in
      tool) expect "$fault, $format: the message 1000" grep -q '^@!@!@STARTMSG 1000:1 @!@!@$' out ;;
      json) expect "$fault, $format: one document" python3 -c 'import json, sys; d = json.load(open("out")); sys.exit((d["verdict"], d["status"], d["code"]) != ("error", 255, 1000))' ;;
    esac
  done
done

# Waits until a run has its folder with states, and so is in the middle of its search.
wait_for_states() {
  tries=0
  while empty states && [ $tries -lt 100 ]; do sleep 0.05; tries=$((tries + 1)); done
  sleep 0.2
}

# The processes of this script's runs, by the folder in their arguments.
runs_left() { ps -eo args | grep -F "$work/states" | grep -v grep | grep -c . || true; }

for signal in INT TERM HUP; do
  python3 - "$program" "$work/states" $signal <<'SCRIPT' && ok "SIG$signal ends the run, as a shell expects" || { wrong "SIG$signal ends the run, as a shell expects"; }
import os, signal, subprocess, sys, time
program, states, name = sys.argv[1:]
number = getattr(signal, "SIG" + name)
run = subprocess.Popen([program, "check", "-metadir", states, "Endless"], stdout=subprocess.DEVNULL)
for _ in range(100):
    time.sleep(0.05)
    if os.listdir(states): break
time.sleep(0.2)
run.send_signal(number)
sys.exit(run.wait(timeout=10) != -number)
SCRIPT
  expect "SIG$signal: no states stay" empty states
  expect "SIG$signal: no process stays" [ "$(runs_left)" -eq 0 ]
done

"$program" check -metadir "$work/states" Endless > out 2>&1 &
parent=$!
wait_for_states
expect "a run has a parent and a child" [ "$(runs_left)" -eq 2 ]
kill -KILL $parent
wait $parent 2> err || true
tries=0
while [ "$(runs_left)" -gt 0 ] && [ $tries -lt 100 ]; do sleep 0.05; tries=$((tries + 1)); done
expect "a killed parent leaves no process" [ "$(runs_left)" -eq 0 ]
expect "a killed parent leaves no states" empty states

printf 'one\ntwo\n' > lines
{ "$program" parse Slow.tla > out; cat > rest; } < lines
expect "the standard input stays for others" cmp -s lines rest
status=0
"$program" check Slow < /dev/null > out 2>&1 || status=$?
expect "a run without input is complete" [ "$status" -eq 0 ]
"$program" check -metadir "$work/states" Endless 2> err | head -1 > out || true
expect "a reader that goes away ends the run" grep -q 'Computing initial states' out
expect "a reader that goes away: no states stay" empty states
expect "a reader that goes away: no process stays" [ "$(runs_left)" -eq 0 ]

# The times of the phases against the time outside. Another run comes first, so that the files are in memory.
start=$(now)
"$program" check --format json Slow > out
end=$(now)
python3 - $((end - start)) <<'SCRIPT' && ok "the phases add up to the wall time" || { wrong "the phases add up to the wall time"; }
import json, sys
wall = int(sys.argv[1]) / 1e9
times = json.load(open("out"))["time_us"]
phases = sum(time for name, time in times.items() if name != "total") / 1e6
print(f"wall {wall:.3f}s, phases {phases:.3f}s, {100 * (1 - phases / wall):.2f}% apart: " + ", ".join(f"{k} {v / 1e6:.3f}" for k, v in times.items()))
sys.exit(not (wall > 1 and abs(wall - phases) <= 0.05 * wall and times["total"] == round(phases * 1e6)))
SCRIPT
exit $failed
