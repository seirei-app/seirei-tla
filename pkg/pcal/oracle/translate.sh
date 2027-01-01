#!/bin/sh
# Compares our translation of each PlusCal algorithm with the one of the PlusCal translator: every line
# between the markers, the line with the checksums, and which files are refused. FIRST picks other
# generated algorithms than the default ones, so that several runs cover more.
set -eu

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
tlaplus_commit=76957193632dfd942458f266b907ed32d591e4fd
jar_sha256=31fe0a81bb10c68f42b1a3fbfb9b3134122e866bfe6191869291b4d41a55191c
generated_algorithms=1200

[ $# -eq 3 ] || [ $# -eq 4 ] || {
  echo "usage: translate.sh EXAMPLES_CHECKOUT TLAPLUS_CHECKOUT TLA2TOOLS_JAR [FIRST]" >&2; exit 2; }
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

out=$(mktemp -d "${TMPDIR:-/tmp}/pcal-translations.XXXXXX")
trap 'rm -rf "$out"' EXIT
# `pcal` needs `syntax` beside it, and the tests of `syntax` need `checkout`.
mkdir -p "$out/workspace/pkg/pcal" "$out/workspace/pkg/syntax" "$out/workspace/pkg/checkout" "$out/run"
cp "$workspace/workspace.blood" "$out/workspace"
cp "$workspace"/pkg/syntax/*.blood "$out/workspace/pkg/syntax"
cp "$workspace"/pkg/checkout/*.blood "$out/workspace/pkg/checkout"
cp "$package"/*.blood "$out/workspace/pkg/pcal"
cp "$package/oracle/package.blood" "$package/oracle/translation_tests.blood" "$out/workspace/pkg/pcal"

cd "$out/run"
"${JAVA:-java}" -Xmx3g -cp "$jar" "$package/oracle/PcalTranslations.java" "$out" "$tlaplus" "$examples" "$first" "$generated_algorithms"

cd "$out/workspace/pkg/pcal"
SEIREI_PCAL_OUT="$out" "$blood" --db "$out/store" test --release --show-output translation_tests.blood > "$out/log" 2>&1 || {
  grep -A2 '^DIFFERENCE' "$out/log" >&2 || tail -40 "$out/log" >&2
  exit 1; }
# Every part of the test counts on its own.
sed -n 's/^part [0-9]: //p' "$out/log" | awk -F': ' '
  { sum[$1 ": " $2] += $3 } END { for (what in sum) print what ": " sum[what] }' | sort > "$out/counts"
cat "$out/counts"
# A run that compares little must not pass.
at_least() {
  found=$(sed -n "s/^$1: same: //p" "$out/counts")
  [ "${found:-0}" -ge "$2" ] || { echo "only ${found:-0} equal translations in the set $1, expected $2" >&2; exit 1; }
}
at_least examples 420
at_least translator 1008
at_least generated "$generated_algorithms"
