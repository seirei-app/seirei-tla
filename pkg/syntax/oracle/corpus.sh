#!/bin/sh
# Writes corpus/sany-shapes.txt: what SANY makes of every case of the vendored corpus.
set -eu
. "$(dirname "$0")/sany.sh"

[ $# -eq 1 ] || { echo "usage: corpus.sh TLA2TOOLS_JAR" >&2; exit 2; }
use_sany "$1"
sany SanyShapes corpus "$oracle/../corpus" "$oracle/../corpus/sany-shapes.txt"
