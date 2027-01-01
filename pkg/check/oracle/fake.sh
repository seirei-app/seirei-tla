#!/bin/sh
# A second command for test.sh. It gives the recorded answer of a case, or that answer with one planted difference.
# Usage: fake.sh MODE ARGUMENT..., where the arguments are those that TLC gets.
set -eu
corpus=$(cd "$(dirname "$0")/../corpus" && pwd)
mode=$1
once=false
shift
suffix=out
name=
while [ $# -gt 0 ]; do
  case $1 in
    -continue) suffix=continue ;;
    -config) name=$(basename "$2" .cfg); shift ;;
  esac
  shift
done
answer=$corpus/$name.$suffix
[ -f "$answer" ] || answer=$corpus/$name.out
status=$(sed -n '$s/^status //p' "$answer")
case $mode in
  same) edit= ;;
  status) edit=; status=$((status + 1)) ;;
  count) edit='s/^\([0-9]*\) states generated, \([0-9]*\) distinct/\1 states generated, 1\2 distinct/' ;;
  depth) edit='s/^\(The depth of the complete state graph search is \)/\11/' ;;
  trace) edit='/STARTMSG 2217/,/ENDMSG 2217/s/^x = 1$/x = 9/' ;;
  message) edit='s/^Invariant \(.*\) is violated/Invariant Other\1 is violated/' ;;
  reason) edit='s/^: Attempted to check/: Tried to check/' ;;
  place) edit='s/^Evaluating postcondition Post at line/Evaluating postcondition Post at line 9/' ;;
  output) edit='s/^"exit"$/"other"/' ;;
  order) edit='/STARTMSG 2194/,/ENDMSG 2194/d' ;;
  variables) edit='/^\/\\ x = /{N;s/\(.*\)\n\(.*\)/\2\n\1/;}' ;;
  intended) edit='/STARTMSG 2193/,/ENDMSG 2193/d' ;;
  success) edit='/STARTMSG 2128/,$d' ;;
  unsupported) printf '@!@!@STARTMSG 2156:1 @!@!@\nVIEW is not supported.\n@!@!@ENDMSG 2156 @!@!@\n'; exit 255 ;;
  # Changes of a counterexample to a temporal property. Another one need not be wrong.
  shorter) edit='/^@!@!@STARTMSG 2217/{N;/\n2: /{N;N;N;d;};};s/^3: Stuttering$/2: Stuttering/' ;;
  branches) edit='s/problem has 1 branches/problem has 7 branches/' ;;
  graph) edit='s/^\(Checking temporal properties .* with \)/\17/' ;;
  current) edit='s/for the complete state space/for the current state space/' ;;
  refused) edit='s/^TLC cannot handle the temporal formula/The reason is another one:/' ;;
  disallowed | disallowed-trace) edit=; status=255 ;;
  slow) edit='s/^Finished checking temporal properties$/& in 01min 05s at 2027-01-01 10:00:00/' ;;
  uncrashed) answer=$corpus/$name.out; status=12; edit= ;;
  once) edit=; once=true ;;
  numbers) edit='s/^2: </4: </' ;;
  nowhere) edit='s/^[0-9]*: Back to state/9: Back to state/' ;;
  endless) edit='/STARTMSG 2218/,/ENDMSG 2218/d;/STARTMSG 2122/,/ENDMSG 2122/d' ;;
  unnamed) edit='s/^Temporal property .* was violated/Temporal properties were violated/' ;;
  named) edit='s/^Temporal propert.* violated/Temporal property Opens was violated/' ;;
  quiet) edit='/STARTMSG 2259/,/ENDMSG 2259/d' ;;
  initial) edit='/^1: </,/^$/s/^x = 0$/x = 2/' ;;
  action) edit='s/^2: <Next /2: <Back /' ;;
  stutter) edit='s/^@!@!@\(START\|END\)MSG 2122/@!@!@\1MSG 2218/;s/^\([0-9]*\): Back to state.*/'"$(($(grep -c 'STARTMSG 2217' "$answer") + 1))"': Stuttering/' ;;
  back) edit='s/^@!@!@\(START\|END\)MSG 2218/@!@!@\1MSG 2122/;s/^[0-9]*: Stuttering$/1: Back to state: <Next line 7, col 9 to line 7, col 24 of module Live>/' ;;
  longer) edit='/STARTMSG 2218/{s/.*/@!@!@STARTMSG 2217:4 @!@!@\n3: <Next line 7, col 9 to line 7, col 24 of module Live>\nx = 2\n\n@!@!@ENDMSG 2217 @!@!@\n&/;};s/^3: Stuttering$/4: Stuttering/' ;;
  missed) edit='/STARTMSG 2116/,$d' ;;
  invented) edit='/STARTMSG 2193/,/ENDMSG 2193/d'; status=13 ;;
  crash) kill -s SEGV $$ ;;
  hang) exec sleep 600 ;;
  *) echo "fake.sh: unknown mode $mode" >&2; exit 64 ;;
esac
changed() { sed -e '$d' -e "$edit" "$answer"; }
if [ "$mode" = disallowed-trace ]; then edit='/STARTMSG 2217/,/ENDMSG 2217/s/^x = 1$/x = 9/'; fi
if $once; then changed | awk '/^@!@!@STARTMSG/ { inside = 1 } inside || !seen[$0]++; /^@!@!@ENDMSG/ { inside = 0 }'; else changed; fi
if [ "$mode" = invented ]; then
  printf '@!@!@STARTMSG 2116:1 @!@!@\nTemporal property Reach was violated.\n\n@!@!@ENDMSG 2116 @!@!@\n'
  printf '@!@!@STARTMSG 2264:1 @!@!@\nThe following behavior constitutes a counter-example:\n\n@!@!@ENDMSG 2264 @!@!@\n'
  printf '@!@!@STARTMSG 2217:4 @!@!@\n1: <Initial predicate>\nx = 0\n\n@!@!@ENDMSG 2217 @!@!@\n'
  printf '@!@!@STARTMSG 2218:4 @!@!@\n2: Stuttering\n@!@!@ENDMSG 2218 @!@!@\n'
fi
case $mode in disallowed*)
  printf '@!@!@STARTMSG 1000:1 @!@!@\nState 1 of behavior 1 is wrong. The specification does not allow it.\n@!@!@ENDMSG 1000 @!@!@\n' ;;
esac
if [ "$mode" = order ]; then sed -n '/STARTMSG 2194/,/ENDMSG 2194/p' "$answer"; fi
if [ "$mode" = success ] || { [ "$mode" = missed ] && grep -q 'STARTMSG 2116' "$answer"; }; then
  printf '@!@!@STARTMSG 2193:0 @!@!@\nModel checking completed. No error has been found.\n@!@!@ENDMSG 2193 @!@!@\n'
  exit 0
fi
if [ "$mode" = intended ] && [ "$status" -eq 0 ] && grep -q 'STARTMSG 2110:1' "$answer"; then status=12; fi
exit "$status"
