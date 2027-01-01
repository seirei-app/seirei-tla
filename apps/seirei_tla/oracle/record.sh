#!/bin/sh
# Writes what TLC says about its flags, its codes and the cases in ../corpus. With --check it compares instead, and
# changes nothing. Codes.java needs a JDK, so set JAVA if `java` has no compiler.
# Usage: record.sh [--check] TLA2TOOLS_JAR
exec python3 "$(dirname "$0")/record.py" "$@"
