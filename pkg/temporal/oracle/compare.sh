#!/bin/sh
# Compares the verdicts of `find_violation` with TLC's on generated specifications.
set -eu

tlc_revision=76957193632dfd942458f266b907ed32d591e4fd
shares=4

[ $# -eq 1 ] || { echo "usage: compare.sh TLA2TOOLS_JAR" >&2; exit 2; }
jar=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
package=$(cd "$(dirname "$0")/.." && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac

# The v1.8.0 release is rebuilt in place, so the tag alone does not identify the jar.
unzip -p "$jar" META-INF/MANIFEST.MF | tr -d '\r' | grep -qx "X-Git-Revision: $tlc_revision" || {
  echo "$jar was not built from tlaplus/tlaplus $tlc_revision" >&2; exit 1; }

out=$(mktemp -d "${TMPDIR:-/tmp}/temporal-verdicts.XXXXXX")
trap 'rm -rf "$out"' EXIT
mkdir "$out/temporal" "$out/cases"
cp "$package"/*.blood "$out/temporal"
rm "$out/temporal"/*_tests.blood
cp "$package"/oracle/*.blood "$out/temporal"
cd "$out/temporal"
export SEIREI_TEMPORAL_CASES="$out/cases"
"$blood" --db "$out/store" check
"$blood" --db "$out/store" lint
"$blood" --db "$out/store" test --release cases_tests.blood

share=0
while [ $share -lt $shares ]; do
  (
    status=0
    "${JAVA:-java}" -Xmx1g -XX:+UseSerialGC -XX:TieredStopAtLevel=1 "$package/oracle/CompareVerdicts.java" \
      "$jar" "$out/cases" $share $shares >"$out/share-$share.log" 2>&1 || status=$?
    echo $status >"$out/share-$share.status"
  ) &
  share=$((share + 1))
done
wait

failed=0
share=0
while [ $share -lt $shares ]; do
  cat "$out/share-$share.log"
  [ "$(cat "$out/share-$share.status")" = 0 ] || failed=1
  share=$((share + 1))
done
exit $failed
