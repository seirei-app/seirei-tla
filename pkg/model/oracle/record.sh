#!/bin/sh
# Writes what TLC binds for the corpus to ../corpus. With --check it compares instead, and changes nothing.
# Both ask the real command for its exit status too.
set -eu
. "$(dirname "$0")/bind.sh"

check=false
if [ "${1:-}" = --check ]; then check=true; shift; fi
[ $# -eq 1 ] || { echo "usage: record.sh [--check] TLA2TOOLS_JAR" >&2; exit 2; }
use_tlc "$1"
corpus=$(cd "$oracle/../corpus" && pwd)

# TLC writes files next to the module.
mkdir "$out/modules" "$out/bindings"
cp "$corpus"/*.tla "$corpus"/*.cfg "$out/modules"
list_folder "$out/modules" > "$out/cases.tsv"
bindings=$out/bindings
for_each_case "$out/cases.tsv" bind_case

# A module that does not parse is a mistake in the corpus.
if grep -q "^error.*${tab}150\$" "$bindings"/*; then echo "a module does not parse" >&2; exit 1; fi

# The status that the file promises. Empty means that TLC starts to explore, and another status can follow.
promised_status() {
  awk -F '\t' '
    NR == 1 && $1 == "error" { print $3 }
    $1 == "assume" && ($3 == "false" || $3 == "error") { print 10 }
    $1 == "assume" && $3 == "overflow" { print 255 }' "$1"
}

compare_status() {
  mkdir "$out/tmp/states.$1"
  status=0
  # Without the option, the command adds modules of its own to the specification. See ../corpus/README.md.
  (cd "$out/modules" && tlc tlc2.TLC -noGenerateSpecTE -workers 1 -metadir "$out/tmp/states.$1" \
    -config "$1.cfg" "$(basename "$2")") > "$out/tmp/log.$1" 2>&1 || status=$?
  promised=$(promised_status "$bindings/$1.bindings")
  if [ -n "$promised" ]; then
    [ "$status" -eq "$promised" ] && return
  else
    grep -q '^Computing initial states' "$out/tmp/log.$1" && return
  fi
  # Between binding and the assumptions, TLC turns the temporal formulas into tableaus. That can fail too, and
  # the recorded bindings do not say so.
  grep -q '^error' "$bindings/$1.bindings" ||
    { grep -q -e '^Error: TLC cannot handle the temporal formula' -e '^Error: Temporal formula is a tautology' \
      -e '^Error: Temporal formulas containing actions must be of forms' "$out/tmp/log.$1" && return; }
  echo "$1: the command exits with $status, the bindings promise ${promised:-that it explores}" >&2
  return 1
}
for_each_case "$out/cases.tsv" compare_status
echo "The command of TLC exits as recorded."

if $check; then
  for recorded in "$bindings"/*; do cmp "$recorded" "$corpus/$(basename "$recorded")"; done
  echo "The recorded bindings are what TLC says."
else
  cp "$bindings"/* "$corpus"
fi
for recorded in "$corpus"/*.bindings; do
  [ -f "$bindings/$(basename "$recorded")" ] || { echo "$recorded has no configuration, delete it" >&2; exit 1; }
done
echo "$(wc -l < "$out/cases.tsv" | tr -d ' ') cases"
