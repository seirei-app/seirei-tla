# The parts that the scripts of this folder share. The callers set -eu.
# The evaluator's oracle pins the jar and starts the JVMs, so both packages ask the same TLC.
. "$(dirname "$0")/../../eval/oracle/tlc.sh"
tab=$(printf '\t')

# Usage: module_of CONFIG. A first line `\* MODULE Other` names the module. Without it, both have one name.
module_of() {
  name=$(sed -n '1s/^\\\* MODULE \([A-Za-z0-9_]*\) *$/\1/p' "$1")
  echo "$(dirname "$1")/${name:-$(basename "$1" .cfg)}.tla"
}

# Usage: list_folder FOLDER. Writes the index of a folder: the name, the module and the configuration of a case.
list_folder() {
  for config in "$1"/*.cfg; do
    printf '%s\t%s\t%s\n' "$(basename "$config" .cfg)" "$(module_of "$config")" "$config"
  done
}

# Usage: for_each_case INDEX COMMAND. Runs COMMAND NAME MODULE CONFIG for every line, $jobs at a time, and fails
# if one of them fails.
for_each_case() {
  running=""
  worker=0
  while [ "$worker" -lt "$jobs" ]; do
    awk -v jobs="$jobs" -v worker="$worker" 'NR % jobs == worker' "$1" > "$out/tmp/cases.$worker"
    (
      failed=0
      while IFS=$tab read -r name module config; do
        "$2" "$name" "$module" "$config" < /dev/null || failed=1
      done < "$out/tmp/cases.$worker"
      exit $failed
    ) &
    running="$running $!"
    worker=$((worker + 1))
  done
  all=0
  for job in $running; do wait "$job" || all=1; done
  return $all
}

# Writes $bindings/NAME.bindings. The caller sets $bindings, $libraries to more folders with modules, and $options.
bind_case() {
  tlc Bind ${options:-} "$2" "$3" "$bindings/$1.bindings" ${libraries:-}
}
