#!/bin/sh
# Compares a checker with TLC on random models. The same seed gives the same model, so one model runs again with its
# seed and the count 1. With --keep the models stay in a new folder. With --symmetry they have a SYMMETRY or a VIEW.
# Usage: random.sh [--keep FOLDER] [--symmetry] TLA2TOOLS_JAR FIRST_SEED COUNT [COMPARE_OPTION]... (--self | -- COMMAND [ARGUMENT]...)
set -eu
here=$(cd "$(dirname "$0")" && pwd)
keep= symmetry=
if [ "${1:-}" = --keep ]; then keep=$2; shift 2; fi
if [ "${1:-}" = --symmetry ]; then symmetry=$1; shift; fi
[ $# -ge 4 ] || { sed -n 's/^# \(Usage: .*\)/\1/p' "$0" >&2; exit 2; }
jar=$1 first=$2 count=$3
shift 3
if [ -n "$keep" ]; then mkdir "$keep"; folder=$keep; else
  folder=$(mktemp -d "${TMPDIR:-/tmp}/check-random.XXXXXX")
  trap 'rm -rf "$folder"' EXIT
fi
python3 "$here/models.py" $symmetry "$first" "$count" "$folder"
if [ -n "$keep" ]; then "$here/record.sh" "$jar" "$folder"; fi
"$here/compare.sh" "$jar" "$folder" "$@"
