#!/bin/sh
# Writes what TLC's command prints for apps/seirei_tla/evaluate/Registers.tla to Registers.printed next to it.
# With --check it compares instead, and changes nothing. It leaves out the lines about the run, and those that TLC
# puts around the message of the error.
set -eu
. "$(dirname "$0")/tlc.sh"

check=false
if [ "${1:-}" = --check ]; then check=true; shift; fi
[ $# -eq 1 ] || { echo "usage: registers.sh [--check] TLA2TOOLS_JAR" >&2; exit 2; }
use_tlc "$1"
recorded=$(cd "$oracle/../../../apps/seirei_tla/evaluate" && pwd)

# TLC writes files next to the module.
mkdir "$out/modules"
cp "$recorded/Registers.tla" "$recorded/Registers.cfg" "$out/modules"
status=0
(cd "$out/modules" && tlc tlc2.TLC -noGenerateSpecTE -workers 1 -metadir "$out/tmp/states" Registers.tla) \
  > "$out/log" 2>&1 || status=$?
# The last assumption fails.
[ "$status" -eq 10 ] || { cat "$out/log" >&2; echo "TLC exits with $status" >&2; exit 1; }
sed -e '1,/^Starting/d' -e '/^Finished in/,$d' \
  -e '/^Error: Evaluating assumption/,/^but it produced the following error:/d' "$out/log" > "$out/printed"

if $check; then
  cmp "$out/printed" "$recorded/Registers.printed"
  echo "The recorded lines are what TLC prints."
else
  cp "$out/printed" "$recorded/Registers.printed"
fi
