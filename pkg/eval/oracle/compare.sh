#!/bin/sh
# Compares the evaluator with TLC on random expressions that are not in the corpus. It writes a module for
# every seed from FIRST_SEED on, records TLC's answers, and replays them with the corpus test.
set -eu
. "$(dirname "$0")/tlc.sh"

[ $# -ge 2 ] && [ $# -le 4 ] || {
  echo "usage: compare.sh TLA2TOOLS_JAR FIRST_SEED [MODULES] [EXPRESSIONS]" >&2; exit 2; }
first=$2
modules=${3:-4}
expressions=${4:-300}
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac
use_tlc "$1"

mkdir "$out/corpus"
seed=$first
while [ "$seed" -lt $((first + modules)) ]; do
  "$java" -cp "$out/classes" RandomExpressions "$seed" "$expressions" "$out/corpus" "Random$seed" standard
  seed=$((seed + 1))
done
record_folder "$out/corpus" "$out/corpus"
echo "Recorded $modules modules with $expressions expressions, from seed $first."

package=$(cd "$oracle/.." && pwd)
test=$package/corpus_tests.blood
[ -f "$test" ] || { echo "$test is missing, so nothing was replayed" >&2; exit 1; }
cd "$package"
if ! SEIREI_EVAL_CORPUS=$out/corpus "$blood" test "$test"; then
  # The trap deletes the modules, and the seed makes them again.
  echo "Rerun one module with: compare.sh TLA2TOOLS_JAR SEED 1 $expressions" >&2
  exit 1
fi
