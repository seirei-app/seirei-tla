# The part that compare.sh and corpus.sh share. After `use_sany JAR`, `sany CLASS ARGS` runs a class
# of this folder with that jar, and `out` is a scratch folder that goes away on exit.

sany_revision=76957193632dfd942458f266b907ed32d591e4fd
oracle=$(cd "$(dirname "$0")" && pwd)

use_sany() {
  jar=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
  # The v1.8.0 release is rebuilt in place, so the tag alone does not identify the jar.
  unzip -p "$jar" META-INF/MANIFEST.MF | tr -d '\r' | grep -qx "X-Git-Revision: $sany_revision" || {
    echo "$jar was not built from tlaplus/tlaplus $sany_revision" >&2; exit 1; }
  out=$(mktemp -d "${TMPDIR:-/tmp}/sany.XXXXXX")
  trap 'rm -rf "$out"' EXIT
  mkdir "$out/classes"
  "${JAVA:-java}" -m jdk.compiler/com.sun.tools.javac.Main -cp "$jar" -d "$out/classes" "$oracle"/*.java
}

sany() {
  nice "${JAVA:-java}" -XX:+UseSerialGC -Xss16m -cp "$jar:$out/classes" "$@"
}
