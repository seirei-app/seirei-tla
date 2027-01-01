#!/bin/sh
# Lets TLC judge every counterexample that a checker reports for a temporal property, on every case of a folder.
# Usage: lassos.sh [--jobs N] [--only TEXT] [--timeout SECONDS] TLA2TOOLS_JAR FOLDER (--self | -- COMMAND [ARGUMENT]...)
exec python3 "$(dirname "$0")/lassos.py" "$@"
