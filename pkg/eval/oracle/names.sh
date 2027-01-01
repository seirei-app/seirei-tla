#!/bin/sh
# Compares the order of names with TLC's for every model of tlaplus/Examples.
set -eu
. "$(dirname "$0")/tlc.sh"

examples_sha256=14facdc926795c2b89f4288cac666ed81d63a0ce300376942edb55ec4ad7a530

[ $# -eq 4 ] || {
  echo "usage: names.sh TLA2TOOLS_JAR EXAMPLES_ARCHIVE TLAPM_LIBRARY COMMUNITY_MODULES" >&2; exit 2; }
tlapm_library=$(cd "$3" && pwd)
community_modules=$(cd "$4" && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac
echo "$examples_sha256  $2" | sha256sum --check --quiet
use_tlc "$1"
mkdir "$out/examples" "$out/names"
tar -xzf "$2" -C "$out/examples" --strip-components=1

record_one() {
  folder=$(dirname "$1")
  module=$(basename "$1" .cfg)
  tlc Names "$folder" "$module" "$module" "$out/names/$2" "$folder" "$tlapm_library" "$community_modules" || return 0
  printf '%s\t%s\t%s\t%s\n' "$folder/$module.tla" "$1" "$out/names/$2" "$tlapm_library:$community_modules" \
    > "$out/names/$2.case"
}

find "$out/examples/specifications" -name '*.cfg' | LC_ALL=C sort > "$out/configs"
count=0
while read -r config; do
  # A configuration without a module of its name belongs to a module that another one covers.
  [ -f "${config%.cfg}.tla" ] || continue
  count=$((count + 1))
  record_one "$config" "$count" &
  if [ $((count % jobs)) -eq 0 ]; then wait; fi
done < "$out/configs"
wait
cat "$out/names"/*.case > "$out/list"
echo "Recorded $(wc -l < "$out/list" | tr -d ' ') of $count modules."
cd "$oracle/.."
SEIREI_EVAL_NAMES=$out/list "$blood" test names_tests.blood --show-output
