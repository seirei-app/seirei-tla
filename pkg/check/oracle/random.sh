#!/bin/sh
# Compares a checker with TLC on random models. The same seed gives the same model, so one model runs again with its
# seed and the count 1. With --live the models have fairness and temporal properties. With --keep the models stay in a
# new folder.
# Usage: random.sh [--live] [--keep FOLDER] TLA2TOOLS_JAR FIRST_SEED COUNT [COMPARE_OPTION]... (--self | -- COMMAND [ARGUMENT]...)
set -eu
here=$(cd "$(dirname "$0")" && pwd)
models=models.py
keep=
if [ "${1:-}" = --live ]; then models=live_models.py; shift; fi
if [ "${1:-}" = --keep ]; then keep=$2; shift 2; fi
[ $# -ge 4 ] || { sed -n 's/^# \(Usage: .*\)/\1/p' "$0" >&2; exit 2; }
jar=$1 first=$2 count=$3
shift 3
if [ -n "$keep" ]; then mkdir "$keep"; folder=$keep; else
  folder=$(mktemp -d "${TMPDIR:-/tmp}/check-random.XXXXXX")
  trap 'rm -rf "$folder"' EXIT
fi
python3 "$here/$models" "$first" "$count" "$folder"
if [ -n "$keep" ]; then "$here/record.sh" "$jar" "$folder"; fi
"$here/compare.sh" "$jar" "$folder" "$@"
