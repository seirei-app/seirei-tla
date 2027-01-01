#!/bin/sh
set -eu
. "$(dirname "$0")/../../syntax/oracle/sany.sh"

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
examples_sha256=14facdc926795c2b89f4288cac666ed81d63a0ce300376942edb55ec4ad7a530
mutants=20000
mutant_seed=14
jobs=3

[ $# -eq 4 ] || {
  echo "usage: compare.sh EXAMPLES TLA2TOOLS_JAR TLAPM_LIBRARY COMMUNITY_MODULES" >&2
  echo "EXAMPLES is a checkout, or the folder that 'blood run oracle.main -- fetch' downloads to" >&2
  exit 2; }
examples=$(cd "$1" && pwd)
tlapm_library=$(cd "$3" && pwd)
community_modules=$(cd "$4" && pwd)
package=$(cd "$oracle/.." && pwd)
repository=$(cd "$package/../.." && pwd)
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
resolve corpus "$cases/corpus.cases" "$package/corpus" &
from_corpus=$!
resolve quirks "$cases/quirks.cases" "$oracle/quirks" &
wait_for "$from_examples" "$from_corpus" "$!"
for recorded in corpus quirks; do
  LC_ALL=C sed "s|$package/||g" "$cases/$recorded.cases" | cmp - "$package/corpus/$recorded.cases" || {
    echo "corpus/$recorded.cases is not what SANY says; run oracle/record.sh" >&2; exit 1; }
done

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
work=$out/work/pkg/sema
mkdir -p "$out/work/pkg/syntax" "$work/oracle"
cp "$repository"/workspace.blood "$repository"/package.lock "$out/work"
cp "$repository"/pkg/syntax/*.blood "$out/work/pkg/syntax"
cp -r "$repository/pkg/checkout" "$out/work/pkg"
cp -r "$package"/*.blood "$package"/modules "$package"/corpus "$work"
cp -r "$oracle"/quirks "$work/oracle"
cp "$oracle"/*.blood "$work"
cd "$work"
export SEIREI_SANY_CASES="$cases"
nice "$blood" --db "$out/store" check
nice "$blood" --db "$out/store" lint

# Each part has a process and a store of its own, so they can run at the same time.
compare() {
  nice "$blood" --db "$out/store-$1" test --release --show-output "$2" -k "$3" > "$out/$1.out" 2>&1
}
finish() {
  failed=
  for job in "$@"; do wait "${job#*:}" || failed=yes; done
  for job in "$@"; do grep -v '^$' "$out/${job%%:*}.out"; done
  [ -z "$failed" ] || exit 1
}
compare mutants-1 module_tests.blood "part 1" & first=$!
compare mutants-2 module_tests.blood "part 2" & second=$!
compare mutants-3 module_tests.blood "part 3" & third=$!
finish "mutants-1:$first" "mutants-2:$second" "mutants-3:$third"
compare examples module_tests.blood "examples" & first=$!
compare recorded corpus_tests.blood "recorded" & second=$!
finish "examples:$first" "recorded:$second"

"$oracle/enabled.sh" "$jar"
