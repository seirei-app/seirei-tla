#!/bin/sh
# Checks that ENABLED has the same value in an instance as in a module expanded by hand.
set -eu
. "$(dirname "$0")/../../syntax/oracle/sany.sh"

[ $# -eq 1 ] || { echo "usage: enabled.sh TLA2TOOLS_JAR" >&2; exit 2; }
use_sany "$1"
modules=$oracle/quirks/enabled

evaluate() {
  mkdir -p "$out/$1/tmp"
  (cd "$modules" && sany -Xmx512m -Djava.io.tmpdir="$out/$1/tmp" -Dtlc2.tool.impl.Tool.cdot=true tlc2.TLC \
    -workers 1 -deadlock -noGenerateSpecTE -metadir "$out/$1/states" -config Enabled.cfg "$1.tla") \
    > "$out/$1/output" 2>&1 || echo failed > "$out/$1/failed"
  grep '^"<<' "$out/$1/output" | sort > "$out/$1/values" || echo failed > "$out/$1/failed"
}

expect() {
  [ "$(cat "$out/$1/values")" = "$2" ] && [ ! -e "$out/$1/failed" ] || {
    echo "$1 has other values than the ones on record" >&2; cat "$out/$1/output" >&2; exit 1; }
}

evaluate RootInstance &
evaluate RootExpanded &
wait
evaluate RootComposed &
evaluate RootComposedExpanded &
evaluate RootArgument &
wait
evaluate RootReach &
evaluate RootReachExpanded &
wait
evaluate RootMoved &
evaluate RootMovedExpanded &
wait

compare() {
  for name in "$1" "$2"; do
    [ ! -e "$out/$name/failed" ] && [ "$(wc -l < "$out/$name/values")" -eq "$3" ] || {
      echo "$name did not run" >&2; cat "$out/$name/output" >&2; exit 1; }
  done
  diff "$out/$1/values" "$out/$2/values" || { echo "$1 and $2 differ" >&2; exit 1; }
  cat "$out/$1/values"
}
compare RootInstance RootExpanded 9
compare RootReach RootReachExpanded 3
echo "The instance and the expanded module have the same values."

# These two record where the pinned checker itself does not follow the substitution.
expect RootComposed '"<<\"Composed\", 0, FALSE>>"
"<<\"Composed\", 1, FALSE>>"
"<<\"Composed\", 2, FALSE>>"'
expect RootComposedExpanded '"<<\"Composed\", 0, TRUE>>"
"<<\"Composed\", 1, TRUE>>"
"<<\"Composed\", 2, TRUE>>"'
recursive='<<TRUE, FALSE, TRUE, FALSE>>'
outside='<<TRUE, FALSE, TRUE, FALSE, TRUE, FALSE, TRUE>>'
path='<<TRUE, FALSE, TRUE, FALSE, FALSE>>'
expect RootMovedExpanded "$(for x in 0 1 2; do
  echo "\"<<\\\"Moved\\\", $x, $recursive, $outside, $path>>\""; done)"
recursive='<<TRUE, TRUE, FALSE, FALSE>>'
outside='<<TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE>>'
path='<<TRUE, FALSE, FALSE, FALSE, FALSE>>'
expect RootMoved "$(for x in 0 1 2; do
  echo "\"<<\\\"Same\\\", $x, $recursive, $outside, $path>>\""; done)"
[ -e "$out/RootArgument/failed" ] && grep -q "the identifier x is either undefined" "$out/RootArgument/output" || {
  echo "RootArgument no longer fails" >&2; exit 1; }
echo "As on record, the checker has other values for RootComposed and RootMoved, and cannot evaluate RootArgument."
