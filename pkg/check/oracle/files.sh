#!/bin/sh
# Writes what TLC answers for the cases in ../files, and the files that it writes. With --check it compares instead, and
# changes nothing.
# Usage: files.sh [--check] [--jobs N] [--only TEXT] TLA2TOOLS_JAR
exec python3 "$(dirname "$0")/files.py" "$@"
