#!/bin/sh
# Checks that compare.sh finds planted differences in the recorded answers, and nothing else. It starts no JVM.
# Usage: test.sh TLA2TOOLS_JAR
set -eu
here=$(cd "$(dirname "$0")" && pwd)
jar=$1
failed=0

# Usage: expect STATUS TEXT MODE ONLY [OPTION]...
expect() {
  status=$1 text=$2 mode=$3 only=$4
  shift 4
  got=0
  said=$("$here/compare.sh" --only "$only" "$@" "$jar" "$here/../corpus" -- sh "$here/fake.sh" "$mode" 2>&1) || got=$?
  case $said in *"$text"*) found=true ;; *) found=false ;; esac
  if [ "$got" -eq "$status" ] && $found; then echo "ok: $mode"; else
    echo "FAILED: $mode: expected status $status and \`$text\`, got $got and:" >&2
    echo "$said" >&2
    failed=1
  fi
}

expect 0 ' 0 intended, 0 unsupported, 0 different' same ''
expect 1 'differences in status: ' status Verdicts
expect 1 'differences in counts: ' count ErrorsInvariantComparison
expect 1 'differences in depth: ' depth ErrorsInvariantComparison
expect 1 'differences in trace: ' trace ErrorsInvariantComparison
expect 1 'differences in messages: ' message VerdictsInvariantSecond
expect 1 'differences in messages: ' reason ErrorsNextComparison
expect 1 'differences in messages: ' place ErrorsPostComparison
expect 1 'differences in output: ' output ExitNext
expect 1 'differences in order: ' order VerdictsSuccess
expect 0 '1 agree, 1 intended, 0 unsupported, 0 different' intended VerdictsInvariantSecond
expect 0 'intended: 2 order of variables' variables VerdictsInvariantSecond
expect 1 'differences in trace: ' variables TracesAliasPrimes
expect 1 'differences in status: ' success StatesNextToNatInvariant
expect 0 '0 agree, 0 intended, 2 unsupported, 0 different' unsupported VerdictsInvariantSecond
expect 1 '+signal 11' crash VerdictsInvariantSecond
expect 1 '+timeout after 1 s' hang VerdictsInvariantSecond --timeout 1
expect 0 'without the messages 2194: 2 agree' depth ErrorsInvariantComparison --ignore 2194
exit $failed
