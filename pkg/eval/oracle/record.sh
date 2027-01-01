#!/bin/sh
# Writes what TLC answers for the corpus to ../corpus. With --check it compares instead, and changes nothing.
set -eu
. "$(dirname "$0")/tlc.sh"

random_seed=17
random_count=300

check=false
if [ "${1:-}" = --check ]; then check=true; shift; fi
[ $# -eq 1 ] || { echo "usage: record.sh [--check] TLA2TOOLS_JAR" >&2; exit 2; }
use_tlc "$1"
corpus=$(cd "$oracle/../corpus" && pwd)

mkdir "$out/modules" "$out/answers"
cp "$corpus"/*.tla "$corpus"/*.cfg "$out/modules"
"$java" -cp "$out/classes" RandomExpressions "$random_seed" "$random_count" "$out/modules" Random
"$java" -cp "$out/classes" RandomExpressions "$random_seed" "$random_count" "$out/modules" RandomStandard standard
record_folder "$out/modules" "$out/answers"
cp "$out/modules"/Random*.tla "$out/modules"/Random*.cfg "$out/answers"

if $check; then
  for recorded in "$out/answers"/*; do cmp "$recorded" "$corpus/$(basename "$recorded")"; done
  echo "The recorded answers are what TLC says."
else
  cp "$out/answers"/* "$corpus"
fi
cat "$out/answers"/*.answers | wc -l | tr -d ' ' | sed 's/$/ cases/'
