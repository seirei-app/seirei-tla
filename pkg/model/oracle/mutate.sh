#!/bin/sh
# Changes configurations of the corpus at random and records what TLC binds for them. With the cases.tsv that
# examples.sh wrote, it also changes configurations of the smaller examples. The same seed gives the same cases.
set -eu
. "$(dirname "$0")/bind.sh"

[ $# -ge 4 ] || {
  echo "usage: mutate.sh TLA2TOOLS_JAR SEED COUNT OUT_DIR [EXAMPLES_CASES [LIBRARY]...]" >&2; exit 2; }
seed=$2
count=$3
mkdir "$4" "$4/corpus" "$4/bindings"
target=$(cd "$4" && pwd)
bindings=$target/bindings
examples=${5:-/dev/null}
use_tlc "$1"
corpus=$(cd "$oracle/../corpus" && pwd)
cp "$corpus"/*.tla "$corpus"/*.cfg "$target/corpus"
{ list_folder "$target/corpus"; cat "$examples"; } > "$out/start.tsv"
if [ $# -gt 5 ]; then shift 5; libraries=$*; fi

"$java" -cp "$out/classes" Mutate "$seed" "$count" "$out/start.tsv" "$target"
for_each_case "$target/cases.tsv" bind_case || echo "Some cases have no bindings. The reasons are above." >&2
echo "Recorded $(ls "$bindings" | wc -l | tr -d ' ') of $count cases, from seed $seed."
