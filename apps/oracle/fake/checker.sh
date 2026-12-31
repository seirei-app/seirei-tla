#!/bin/sh
fixtures="$(dirname "$0")/../fixtures"
recorded="$fixtures/die-hard.out"
case "$1" in
same) cat "$recorded"; exit 12 ;;
count) sed 's/ 14 distinct states found/ 15 distinct states found/' "$recorded"; exit 12 ;;
verdict) cat "$fixtures/hour-clock.out"; exit 0 ;;
crash) kill -s SEGV $$ ;;
hang) exec sleep 600 ;;
*) echo "checker.sh: unknown mode '$1'" >&2; exit 64 ;;
esac
