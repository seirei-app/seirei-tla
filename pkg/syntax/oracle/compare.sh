#!/bin/sh
# Lexes every tlaplus/Examples module and compares our tokens with SANY's.
#
# Usage: compare.sh EXAMPLES_CHECKOUT TLA2TOOLS_JAR
#
# BLOOD names the compiler to test (default: blood). JAVA names a JDK 21 launcher (default: java).
set -eu

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
sany_revision=76957193632dfd942458f266b907ed32d591e4fd
generated_files=3000

[ $# -eq 2 ] || { sed -n '4p' "$0" >&2; exit 2; }
examples=$(cd "$1" && pwd)
jar=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
package=$(cd "$(dirname "$0")/.." && pwd)

found=$(git -C "$examples" rev-parse HEAD)
[ "$found" = "$examples_commit" ] || {
  echo "$examples is at $found, expected $examples_commit" >&2; exit 1; }
[ -z "$(git -C "$examples" status --porcelain)" ] || {
  echo "$examples has local changes" >&2; exit 1; }
# The v1.8.0 release is rebuilt in place, so the tag alone does not identify the jar.
unzip -p "$jar" META-INF/MANIFEST.MF | tr -d '\r' | grep -qx "X-Git-Revision: $sany_revision" || {
  echo "$jar was not built from tlaplus/tlaplus $sany_revision" >&2; exit 1; }

out=$(mktemp -d "${TMPDIR:-/tmp}/sany-tokens.XXXXXX")
trap 'rm -rf "$out"' EXIT
"${JAVA:-java}" -cp "$jar" "$package/oracle/SanyTokens.java" "$out" "$examples" "$generated_files"

mkdir "$out/syntax"
cp "$package"/*.blood "$out/syntax"
cp "$package"/oracle/*.blood "$out/syntax"
cd "$out/syntax"
export SEIREI_TLA_EXAMPLES="$examples" SEIREI_SANY_DUMPS="$out/dumps"
blood=${BLOOD:-blood}
"$blood" --db "$out/store" check
"$blood" --db "$out/store" lint
"$blood" --db "$out/store" test --release --show-output corpus_tests.blood
