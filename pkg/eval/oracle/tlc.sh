# The parts that the scripts of this folder share. The callers set -eu.
jar_sha256=31fe0a81bb10c68f42b1a3fbfb9b3134122e866bfe6191869291b4d41a55191c
oracle=$(cd "$(dirname "$0")" && pwd)
java=${JAVA:-java}
jobs=${JOBS:-4}

# Usage: use_tlc TLA2TOOLS_JAR
use_tlc() {
  jar=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
  # The v1.8.0 asset is rebuilt upstream from time to time, so the tag does not identify the jar.
  echo "$jar_sha256  $jar" | sha256sum --check --status || {
    echo "$jar is not the jar that made the recorded answers" >&2; exit 1; }
  out=$(mktemp -d "${TMPDIR:-/tmp}/eval-oracle.XXXXXX")
  trap 'rm -rf "$out"' EXIT
  mkdir "$out/classes" "$out/tmp"
  "$java" -m jdk.compiler/com.sun.tools.javac.Main -cp "$jar" -d "$out/classes" "$oracle"/*.java
}

# Runs a class of this folder. Each JVM has its own folder for the modules that TLC unpacks.
# A level of recursion looks names up in a context that every level makes longer, so a runaway recursion costs the
# square of its depth. This stack is at least eight times the default one, and takes seconds.
tlc() {
  scratch=$(mktemp -d "$out/tmp/XXXXXX")
  nice "$java" -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xmx1g -Xss16m -Djava.io.tmpdir="$scratch" \
    -cp "$jar:$out/classes" "$@"
}

# Usage: record_folder FOLDER TARGET. Records every module of FOLDER that has a configuration.
record_folder() {
  for_each_module "$1" record_answers "$1" "$2"
}

record_answers() {
  tlc Record "$1" "$3" "$2/$3.answers" "$2/$3.names"
}

# Usage: for_each_module FOLDER COMMAND... Runs COMMAND with the name of each module that has a configuration.
for_each_module() {
  configs=$1
  shift
  running=""
  count=0
  for config in "$configs"/*.cfg; do
    "$@" "$(basename "$config" .cfg)" &
    running="$running $!"
    count=$((count + 1))
    if [ $((count % jobs)) -eq 0 ]; then
      for job in $running; do wait "$job"; done
      running=""
    fi
  done
  for job in $running; do wait "$job"; done
}
