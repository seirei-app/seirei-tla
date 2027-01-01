#!/bin/sh
# Records what TLC binds for every configuration of tlaplus/Examples. OUT_DIR gets a copy of the examples, one
# .bindings file for each case, and cases.tsv with the name, the module and the configuration of each case.
set -eu
. "$(dirname "$0")/bind.sh"

examples_sha256=14facdc926795c2b89f4288cac666ed81d63a0ce300376942edb55ec4ad7a530

[ $# -eq 5 ] || {
  echo "usage: examples.sh TLA2TOOLS_JAR EXAMPLES_ARCHIVE TLAPM_LIBRARY COMMUNITY_MODULES OUT_DIR" >&2; exit 2; }
libraries="$(cd "$3" && pwd) $(cd "$4" && pwd)"
echo "$examples_sha256  $2" | sha256sum --check --quiet
mkdir "$5" "$5/examples" "$5/bindings"
target=$(cd "$5" && pwd)
bindings=$target/bindings
use_tlc "$1"
tar -xzf "$2" -C "$target/examples" --strip-components=1
cd "$target/examples"

# The manifests name the module of a configuration. In their JSON, a model follows the path of its module.
find specifications -name manifest.json -exec awk -F '"' '
  $2 == "path" && $4 ~ /\.tla$/ { module = $4 }
  $2 == "path" && $4 ~ /\.cfg$/ { print $4 "\t" module }' {} + > "$out/manifests"

# A configuration that no manifest lists belongs to the module with the longest name that starts its own name.
module_by_name() {
  name=${1%.cfg}
  while [ "$name" != "$(dirname "$1")/" ]; do
    if [ -f "$name.tla" ]; then echo "$name.tla"; return; fi
    name=${name%?}
  done
}

find . -name '*.cfg' | sed 's|^\./||' | LC_ALL=C sort > "$out/configs"
while read -r config; do
  module=$(awk -F '\t' -v config="$config" '$1 == config { print $2 }' "$out/manifests")
  [ -n "$module" ] || { module=$(module_by_name "$config"); echo "not in a manifest: $config, ${module:-no module}"; }
  [ -n "$module" ] || continue
  name=$(echo "${config%.cfg}" | sed 's|^specifications/||; s|/|.|g')
  printf '%s\t%s\t%s\n' "$name" "$target/examples/$module" "$target/examples/$config"
done < "$out/configs" > "$out/cases"
grep '^not in a manifest' "$out/cases" || true
grep -v '^not in a manifest' "$out/cases" > "$target/cases.tsv"

for_each_case "$target/cases.tsv" bind_case || echo "Some cases have no bindings. The reasons are above." >&2
echo "Recorded $(ls "$bindings" | wc -l | tr -d ' ') of $(wc -l < "$out/configs" | tr -d ' ') configurations."
