#!/bin/sh
# Writes the trace exploration specifications of TLC for the cases in this folder, and what TLC answers for ours. With
# --check it compares instead, and changes nothing.
# Usage: record.sh [--check] [--jobs N] TLA2TOOLS_JAR
exec python3 "$(dirname "$0")/record.py" "$@"
