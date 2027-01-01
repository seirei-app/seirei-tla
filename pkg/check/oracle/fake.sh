#!/bin/sh
# A second command for test.sh. It gives the recorded answer of a case, or that answer with one planted difference.
# Usage: fake.sh MODE ARGUMENT..., where the arguments are those that TLC gets.
set -eu
corpus=$(cd "$(dirname "$0")/../corpus" && pwd)
mode=$1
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
  crash) kill -s SEGV $$ ;;
  hang) exec sleep 600 ;;
  *) echo "fake.sh: unknown mode $mode" >&2; exit 64 ;;
esac
sed -e '$d' -e "$edit" "$answer"
if [ "$mode" = order ]; then sed -n '/STARTMSG 2194/,/ENDMSG 2194/p' "$answer"; fi
if [ "$mode" = success ]; then
  printf '@!@!@STARTMSG 2193:0 @!@!@\nModel checking completed. No error has been found.\n@!@!@ENDMSG 2193 @!@!@\n'
  exit 0
fi
if [ "$mode" = intended ] && [ "$status" -eq 0 ] && grep -q 'STARTMSG 2110:1' "$answer"; then status=12; fi
exit "$status"
