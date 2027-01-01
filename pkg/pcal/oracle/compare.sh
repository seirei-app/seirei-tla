#!/bin/sh
# Compares our tree for each PlusCal algorithm with what the PlusCal translator makes of the same file.
# FIRST picks other generated algorithms than the default ones, so that several runs cover more.
set -eu

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
tlaplus_commit=76957193632dfd942458f266b907ed32d591e4fd
jar_sha256=31fe0a81bb10c68f42b1a3fbfb9b3134122e866bfe6191869291b4d41a55191c
generated_algorithms=1200

[ $# -eq 3 ] || [ $# -eq 4 ] || {
  echo "usage: compare.sh EXAMPLES_CHECKOUT TLAPLUS_CHECKOUT TLA2TOOLS_JAR [FIRST]" >&2; exit 2; }
first=${4:-0}
examples=$(cd "$1" && pwd)
tlaplus=$(cd "$2" && pwd)
jar=$(cd "$(dirname "$3")" && pwd)/$(basename "$3")
package=$(cd "$(dirname "$0")/.." && pwd)
workspace=$(cd "$package/../.." && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac

pinned() {
  found=$(git -C "$1" rev-parse HEAD)
  [ "$found" = "$2" ] || { echo "$1 is at $found, expected $2" >&2; exit 1; }
  [ -z "$(git -C "$1" status --porcelain)" ] || { echo "$1 has local changes" >&2; exit 1; }
}
pinned "$examples" "$examples_commit"
pinned "$tlaplus" "$tlaplus_commit"
# The v1.8.0 release is rebuilt in place, so the tag alone does not identify the jar.
echo "$jar_sha256  $jar" | sha256sum -c --quiet - || {
  echo "$jar is not the pinned build of the translator" >&2; exit 1; }

out=$(mktemp -d "${TMPDIR:-/tmp}/pcal-trees.XXXXXX")
trap 'rm -rf "$out"' EXIT
# `pcal` needs `syntax` beside it, and the tests of `syntax` need `checkout`.
mkdir -p "$out/workspace/pkg/pcal" "$out/workspace/pkg/syntax" "$out/workspace/pkg/checkout"
cp "$workspace/workspace.blood" "$out/workspace"
cp "$workspace"/pkg/syntax/*.blood "$out/workspace/pkg/syntax"
cp "$workspace"/pkg/checkout/*.blood "$out/workspace/pkg/checkout"
cp "$package"/*.blood "$out/workspace/pkg/pcal"
cp "$package"/oracle/*.blood "$out/workspace/pkg/pcal"
(
  cd "$out/workspace/pkg/pcal"
  "$blood" --db "$out/store" check
  "$blood" --db "$out/store" lint
) &
checks=$!

# The translator can write files into the current directory.
mkdir "$out/run"
cd "$out/run"
"${JAVA:-java}" -cp "$jar" "$package/oracle/PcalTrees.java" dump "$out" "$tlaplus" "$examples" "$first" "$generated_algorithms"
wait "$checks"

cd "$out/workspace/pkg/pcal"
export SEIREI_PCAL_OUT="$out"
status=0
"$blood" --db "$out/store" test --release --show-output corpus_tests.blood || status=1

# The comparison wrote down which labels we ask for. The whole translator now has to agree with them.
cd "$out/run"
"${JAVA:-java}" -cp "$jar" "$package/oracle/PcalTrees.java" verify "$out" "$tlaplus" || status=1
exit $status
