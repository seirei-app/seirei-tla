#!/bin/sh
# Compares a checker with TLC on every case of a folder, and uses the recorded answers of TLC where there are some.
# Usage: compare.sh [--jobs N] [--only TEXT] [--ignore CODE,...] TLA2TOOLS_JAR FOLDER (--self | -- COMMAND [ARGUMENT]...)
exec python3 "$(dirname "$0")/runs.py" compare "$@"
