#!/bin/sh
# Writes what TLC answers for the cases in ../corpus, or in another folder. With --check it compares instead, and
# changes nothing.
# Usage: record.sh [--check] [--jobs N] [--only TEXT] TLA2TOOLS_JAR [FOLDER]
exec python3 "$(dirname "$0")/runs.py" record "$@"
