#!/bin/sh
# Writes what TLC generates for the modules in ../actions. With --check it compares instead, and changes nothing.
set -eu
. "$(dirname "$0")/tlc.sh"
. "$oracle/states.sh"

random_seed=17

check=false
if [ "${1:-}" = --check ]; then check=true; shift; fi
[ $# -eq 1 ] || { echo "usage: actions.sh [--check] TLA2TOOLS_JAR" >&2; exit 2; }
use_tlc "$1"
actions=$(cd "$oracle/../actions" && pwd)

mkdir "$out/modules" "$out/states"
cp "$actions"/*.tla "$actions"/*.cfg "$out/modules"
"$java" -cp "$out/classes" RandomActions "$random_seed" "$out/modules" Random
"$java" -cp "$out/classes" RandomActions "$random_seed" "$out/modules" RandomEffects effects
record_actions "$out/modules" "$out/states"
cp "$out/modules"/Random*.tla "$out/modules"/Random*.cfg "$out/states"

if $check; then
  for recorded in "$out/states"/*; do cmp "$recorded" "$actions/$(basename "$recorded")"; done
  echo "The recorded states are what TLC generates."
else
  cp "$out/states"/* "$actions"
fi
cat "$out/states"/*.states | grep -c '^next' | sed 's/$/ next states/'
