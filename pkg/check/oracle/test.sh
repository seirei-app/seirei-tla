#!/bin/sh
# Checks that compare.sh finds planted differences in the recorded answers, and nothing else, and that lassos.sh rejects
# planted counterexamples that are wrong. TLC runs only for lassos.sh.
# Usage: test.sh TLA2TOOLS_JAR
set -eu
here=$(cd "$(dirname "$0")" && pwd)
jar=$1
failed=0

# Usage: run TOOL STATUS TEXT MODE ONLY [OPTION]...
run() {
  tool=$1 status=$2 text=$3 mode=$4 only=$5
  shift 5
  got=0
  said=$("$here/$tool.sh" --only "$only" "$@" "$jar" "$here/../corpus" -- sh "$here/fake.sh" "$mode" 2>&1) || got=$?
  case $said in *"$text"*) found=true ;; *) found=false ;; esac
  if [ "$got" -eq "$status" ] && $found; then echo "ok: $tool $mode $only"; else
    echo "FAILED: $tool $mode $only: expected status $status and \`$text\`, got $got and:" >&2
    echo "$said" >&2
    failed=1
  fi
}

# Usage: expect STATUS TEXT MODE ONLY [OPTION]...
expect() { run compare "$@"; }

# Usage: judge STATUS TEXT MODE ONLY [OPTION]...
judge() { run lassos "$@"; }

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

# Another counterexample is not a difference, and a wrong verdict is one.
expect 0 'intended: 2 another counterexample' shorter LiveFormsLet
expect 0 'intended: 2 another counterexample' back LiveCutStep
expect 0 'intended: 2 number of branches' branches LiveFormsLet
expect 0 'intended: 2 size of the behavior graph' graph LiveFormsLet
expect 0 '2 agree' slow LiveFormsLet
expect 0 'intended: 1 TLC crashes after a finite violation' uncrashed LivePrefixStep
expect 0 'intended: 2 how often a property prints' once LivePrintsState
expect 0 'intended: 2 part of the state space after an exit' current LiveExitNext
expect 1 'differences in messages: 2' current LiveFormsLet
expect 0 'intended: 2 temporal formula that is refused' refused LiveRefusedHidden
expect 0 'behavior of TLC that the specification does not allow' disallowed ErrorsInvariantComparison
expect 1 'messages: 2, trace: 2' disallowed-trace ErrorsInvariantComparison
expect 1 'differences in status: 2' disallowed LiveFormsLet
violated=0
for answer in "$here"/../corpus/Live*.cfg; do
  name=${answer%.cfg}
  if grep -q 'STARTMSG 2116' "$name.out"; then violated=$((violated + 1)); fi
  if [ -f "$name.continue" ]; then name=$name.continue; else name=$name.out; fi
  if grep -q 'STARTMSG 2116' "$name"; then violated=$((violated + 1)); fi
done
expect 1 " 0 intended, 0 unsupported, $violated different" missed Live
expect 1 'differences in status: 2, messages: 2, trace: 2' invented LiveFormsEventuallyFair
expect 1 'differences in status: 2' status LiveFormsLet
expect 1 'differences in counts: 2' count LiveFormsLet
expect 1 'differences in trace: 2' numbers LiveFormsEventually
expect 1 'differences in trace: 2' nowhere LiveFormsStays
expect 1 'differences in trace: 2' endless LiveFormsEventually
expect 1 'differences in messages: 2' unnamed LiveFormsEventually
expect 1 'differences in messages: 2' named LiveFormsEventually
expect 1 'differences in messages: 2' named LiveNamesSome
expect 1 'differences in messages: 2' quiet LiveFormsRecurs
expect 1 'differences in messages: 2' message LiveContinueBoth

judge 0 '1 accepted, 0 rejected' same LiveFormsEventually
judge 0 '1 accepted, 0 rejected' shorter LiveFormsEventually
judge 1 'the specification does not allow it, status 13' trace LiveFormsEventually
judge 1 'the specification does not allow it, status 13' initial LiveFormsEventually
judge 1 'the specification does not allow it, status 13' action LiveFormsEventually
judge 1 'Temporal property Fair was violated' stutter LivePrefixFair
judge 1 'JudgeConstraint1 is violated' back LiveCutStep
judge 1 'it violates no property, and the report names Recur' longer LiveFormsRecurs
judge 1 'it violates no property, and the report names NeverOne' shorter LivePrefixStep
judge 1 'it violates Finishes, Never, and the report names Opens' named LiveNamesSome
judge 1 'do not have the form that TLC gives them' numbers LiveFormsEventually
judge 1 '0 counterexamples' missed LiveFormsEventually
exit $failed
