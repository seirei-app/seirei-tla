#!/bin/sh
# Compares the states that the evaluator generates with TLC's on random actions that are not in the corpus. It
# writes a module for every seed from FIRST_SEED on, records TLC's states, and replays them with the corpus test.
set -eu
. "$(dirname "$0")/tlc.sh"
. "$oracle/states.sh"

[ $# -ge 2 ] && [ $# -le 3 ] || { echo "usage: compare_actions.sh TLA2TOOLS_JAR FIRST_SEED [MODULES]" >&2; exit 2; }
first=$2
modules=${3:-8}
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac
use_tlc "$1"

mkdir "$out/actions"
seed=$first
while [ "$seed" -lt $((first + modules)) ]; do
  case $((seed % 3)) in 0) operators= ;; 1) operators=standard ;; 2) operators=effects ;; esac
  "$java" -cp "$out/classes" RandomActions "$seed" "$out/actions" "Random$seed" $operators
  seed=$((seed + 1))
done
record_actions "$out/actions" "$out/actions"
echo "Recorded $modules modules from seed $first, with $(cat "$out/actions"/*.states | grep -c '^next') next states."

package=$(cd "$oracle/.." && pwd)
test=$package/actions_tests.blood
[ -f "$test" ] || { echo "$test is missing, so nothing was replayed" >&2; exit 1; }
cd "$package"
if ! SEIREI_EVAL_ACTIONS=$out/actions "$blood" test "$test"; then
  # The trap deletes the modules, and the seed makes them again.
  echo "Rerun one module with: compare_actions.sh TLA2TOOLS_JAR SEED 1" >&2
  exit 1
fi
