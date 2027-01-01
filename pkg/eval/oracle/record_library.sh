#!/bin/sh
# Writes what TLC answers for the modules beyond the standard ones to ../library. With --check it compares instead, and
# changes nothing. --only NAME records one module of that folder.
set -eu
. "$(dirname "$0")/tlc.sh"

check=false
only=""
while :; do
  case "${1:-}" in
    --check) check=true; shift ;;
    --only) only=$2; shift 2 ;;
    *) break ;;
  esac
done
[ $# -eq 2 ] || { echo "usage: record_library.sh [--check] [--only NAME] TLA2TOOLS_JAR COMMUNITY_MODULES_JAR" >&2; exit 2; }
use_tlc "$1" "$2"
corpus=$(cd "$oracle/../library" && pwd)
files=$corpus/files

mkdir "$out/modules" "$out/answers"
# The jars do not have these.
cp "$oracle/../../sema/modules"/tlaps/*.tla "$oracle/../../sema/modules"/apalache/*.tla "$corpus"/*.tla "$out/modules"
if [ -n "$only" ]; then cp "$corpus/$only.cfg" "$out/modules"; else cp "$corpus"/*.cfg "$out/modules"; fi
record_folder "$out/modules" "$out/answers"

if $check; then
  for recorded in "$out/answers"/*; do cmp "$recorded" "$corpus/$(basename "$recorded")"; done
  echo "The recorded answers are what TLC says."
else
  cp "$out/answers"/* "$corpus"
fi
cat "$out/answers"/*.answers | wc -l | tr -d ' ' | sed 's/$/ cases/'
