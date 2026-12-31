#!/bin/sh
# Compares our tree for each configuration with what TLC's own parser reads from the same file.
set -eu

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
jar_sha256=31fe0a81bb10c68f42b1a3fbfb9b3134122e866bfe6191869291b4d41a55191c
generated_files=4000

[ $# -eq 2 ] || { echo "usage: compare.sh EXAMPLES_CHECKOUT TLA2TOOLS_JAR" >&2; exit 2; }
examples=$(cd "$1" && pwd)
jar=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
package=$(cd "$(dirname "$0")/.." && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac

found=$(git -C "$examples" rev-parse HEAD)
[ "$found" = "$examples_commit" ] || {
  echo "$examples is at $found, expected $examples_commit" >&2; exit 1; }
[ -z "$(git -C "$examples" status --porcelain)" ] || {
  echo "$examples has local changes" >&2; exit 1; }
# The v1.8.0 release is rebuilt in place, so the tag alone does not identify the jar.
echo "$jar_sha256  $jar" | sha256sum -c --quiet - || {
  echo "$jar is not the pinned build of TLC" >&2; exit 1; }

out=$(mktemp -d "${TMPDIR:-/tmp}/tlc-configs.XXXXXX")
trap 'rm -rf "$out"' EXIT
"${JAVA:-java}" -cp "$jar" "$package/oracle/TlcConfigs.java" "$out" "$examples" "$generated_files"

mkdir "$out/config"
cp "$package"/*.blood "$out/config"
cp "$package"/oracle/*.blood "$out/config"
cd "$out/config"
export SEIREI_CONFIG_DUMPS="$out/dumps"
"$blood" --db "$out/store" check
"$blood" --db "$out/store" lint
"$blood" --db "$out/store" test --release --show-output corpus_tests.blood
