#!/bin/sh
# Writes what SANY says about the corpus and the quirks to ../corpus, with paths from the package.
set -eu
. "$(dirname "$0")/../../syntax/oracle/sany.sh"

[ $# -eq 1 ] || { echo "usage: record.sh TLA2TOOLS_JAR" >&2; exit 2; }
use_sany "$1"
package=$(cd "$oracle/.." && pwd)
mkdir "$out/tmp"

record() {
  sany -Xmx3g -Djava.io.tmpdir="$out/tmp" SanyResolve "$1" "$out/$1.cases" "$2"
  LC_ALL=C sed "s|$package/||g" "$out/$1.cases" > "$package/corpus/$1.cases"
}

record corpus "$package/corpus" &
corpus=$!
record quirks "$oracle/quirks" &
quirks=$!
wait "$corpus"
wait "$quirks"
