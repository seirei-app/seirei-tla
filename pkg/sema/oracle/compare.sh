#!/bin/sh
set -eu
. "$(dirname "$0")/../../syntax/oracle/sany.sh"

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
examples_sha256=14facdc926795c2b89f4288cac666ed81d63a0ce300376942edb55ec4ad7a530
mutants=20000
mutant_seed=14
jobs=3

[ $# -eq 5 ] || {
  echo "usage: compare.sh EXAMPLES TLA2TOOLS_JAR TLAPM_LIBRARY COMMUNITY_MODULES TLAPLUS_CHECKOUT" >&2
  echo "EXAMPLES is a checkout, or the folder that 'blood run oracle.main -- fetch' downloads to" >&2
  exit 2; }
examples=$(cd "$1" && pwd)
tlapm_library=$(cd "$3" && pwd)
community_modules=$(cd "$4" && pwd)
tlaplus=$(cd "$5" && pwd)
repository=$(cd "$oracle/../../.." && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac

require_commit() {
  found=$(git -C "$1" rev-parse HEAD)
  [ "$found" = "$2" ] || { echo "$1 is at $found, expected $2" >&2; exit 1; }
  [ -z "$(git -C "$1" status --porcelain)" ] || { echo "$1 has local changes" >&2; exit 1; }
}

wait_for() {
  for job in "$@"; do wait "$job"; done
}

require_commit "$tlaplus" "$sany_revision"
use_sany "$2"
archive=$examples/Examples-$examples_commit.tar.gz
if [ -e "$examples/.git" ]; then
  require_commit "$examples" "$examples_commit"
elif [ -f "$archive" ]; then
  echo "$examples_sha256  $archive" | sha256sum --check --quiet
  tar -xzf "$archive" -C "$out"
  examples=$out/Examples-$examples_commit
else
  echo "$examples is not a checkout and has no Examples-$examples_commit.tar.gz" >&2; exit 1
fi

cases=$out/cases
mkdir "$cases" "$out/tmp"

resolve() {
  sany -Xmx3g -Djava.io.tmpdir="$out/tmp" SanyResolve "$@"
}

resolve examples "$cases/examples.cases" "$examples" "$tlapm_library" "$community_modules" &
from_examples=$!
resolve corpus "$cases/corpus.cases" \
  "$tlaplus/tlatools/org.lamport.tlatools/test/tla2sany/semantic" &
from_corpus=$!
resolve quirks "$cases/quirks.cases" "$oracle/quirks" &
wait_for "$from_examples" "$from_corpus" "$!"

started=
part=0
while [ "$part" -lt "$jobs" ]; do
  resolve mutants "$cases/mutants-$part" "$mutants" "$mutant_seed" "$part" "$jobs" \
    "$cases/examples.cases" "$cases/corpus.cases" "$cases/quirks.cases" &
  started="$started $!"
  part=$((part + 1))
done
wait_for $started
cat "$cases"/mutants-* > "$cases/mutants.cases"
rm "$cases"/mutants-*

# BLOOD finds packages through the workspace, and the package of these tests stands in for sema.
mkdir -p "$out/work/pkg/syntax" "$out/work/pkg/sema"
cp "$repository"/workspace.blood "$repository"/package.lock "$out/work"
cp "$repository"/pkg/syntax/*.blood "$out/work/pkg/syntax"
cp -r "$repository"/pkg/sema/*.blood "$repository"/pkg/sema/modules "$out/work/pkg/sema"
cp "$oracle"/*.blood "$out/work/pkg/sema"
cd "$out/work/pkg/sema"
export SEIREI_SANY_CASES="$cases"
nice "$blood" --db "$out/store" check
nice "$blood" --db "$out/store" lint
nice "$blood" --db "$out/store" test --release --show-output $(cd "$oracle" && ls ./*_tests.blood)
