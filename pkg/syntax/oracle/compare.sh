#!/bin/sh
# Compares our lexer and our parser with SANY's, on every tlaplus/Examples module, on every pair of
# operators and on random modules.
set -eu
. "$(dirname "$0")/sany.sh"

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
generated_files=3000
mutants=40000
mutant_seed=10

[ $# -eq 2 ] || { echo "usage: compare.sh EXAMPLES_CHECKOUT TLA2TOOLS_JAR" >&2; exit 2; }
examples=$(cd "$1" && pwd)
package=$(cd "$oracle/.." && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac

found=$(git -C "$examples" rev-parse HEAD)
[ "$found" = "$examples_commit" ] || {
  echo "$examples is at $found, expected $examples_commit" >&2; exit 1; }
[ -z "$(git -C "$examples" status --porcelain)" ] || {
  echo "$examples has local changes" >&2; exit 1; }
use_sany "$2"

mkdir "$out/cases"
sany SanyTokens "$out" "$examples" "$generated_files" &
tokens=$!
sany SanyShapes mutants "$out/cases" "$examples" "$package/corpus" "$mutants" "$mutant_seed" &
mutated=$!
sany SanyShapes corpus "$package/corpus" "$out/sany-shapes.txt"
cmp "$out/sany-shapes.txt" "$package/corpus/sany-shapes.txt" || {
  echo "corpus/sany-shapes.txt is not what SANY says; run oracle/corpus.sh" >&2; exit 1; }
sany SanyShapes modules "$out/cases" "$examples" "$oracle/quirks.txt"
wait "$tokens"
wait "$mutated"

mkdir "$out/syntax"
cp "$package"/*.blood "$out/syntax"
cp "$package"/oracle/*.blood "$out/syntax"
cd "$out/syntax"
export SEIREI_TLA_EXAMPLES="$examples" SEIREI_SANY_DUMPS="$out/dumps" SEIREI_SANY_CASES="$out/cases"
nice "$blood" --db "$out/store" check
nice "$blood" --db "$out/store" lint
nice "$blood" --db "$out/store" test --release --show-output token_tests.blood module_tests.blood
