#!/bin/sh
# Writes random specifications with configurations, and records what TLC binds for them and the values of the parts.
# The same seed gives the same cases.
set -eu
. "$(dirname "$0")/bind.sh"

[ $# -eq 4 ] || { echo "usage: random.sh TLA2TOOLS_JAR SEED COUNT OUT_DIR" >&2; exit 2; }
mkdir "$4" "$4/bindings"
target=$(cd "$4" && pwd)
bindings=$target/bindings
options=--values
use_tlc "$1"

"$java" -cp "$out/classes" RandomSpecs "$2" "$3" "$target"
for_each_case "$target/cases.tsv" bind_case || echo "Some cases have no bindings. The reasons are above." >&2
echo "Recorded $(ls "$bindings" | wc -l | tr -d ' ') of $3 cases, from seed $2. TLC refuses $(grep -l '^error' -r "$bindings" | wc -l | tr -d ' ') of them."
