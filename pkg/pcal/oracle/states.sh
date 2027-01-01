#!/bin/sh
# Translates every PlusCal algorithm of the Examples with the PlusCal translator and with ours, and runs
# TLC on both translations. The verdict, the number of states and the depth have to be equal.
# (`files.sh` checks the checksums.)
#
# Each algorithm has one model. It is the fastest one of the Examples, or a small one from below where
# the Examples have none that ends in about a minute. JOBS runs of TLC go at once.
set -eu

examples_commit=edebd2a47f09eb49e8c5a2fe6ea02259bed252f2
jar_sha256=31fe0a81bb10c68f42b1a3fbfb9b3134122e866bfe6191869291b4d41a55191c

[ $# -eq 2 ] || [ $# -eq 3 ] || { echo "usage: states.sh EXAMPLES_CHECKOUT ORACLE_CACHE [JOBS]" >&2; exit 2; }
examples=$(cd "$1" && pwd)
cache=$(cd "$2" && pwd)
jobs=${3:-4}
jar=$cache/tla2tools-1.8.0-7695719.jar
package=$(cd "$(dirname "$0")/.." && pwd)
workspace=$(cd "$package/../.." && pwd)
blood=$(command -v "${BLOOD:-blood}")
case $blood in /*) ;; *) blood=$PWD/$blood ;; esac

[ "$(git -C "$examples" rev-parse HEAD)" = "$examples_commit" ] || { echo "$examples is not at $examples_commit" >&2; exit 1; }
[ -z "$(git -C "$examples" status --porcelain)" ] || { echo "$examples has local changes" >&2; exit 1; }
echo "$jar_sha256  $jar" | sha256sum -c --quiet - || { echo "$jar is not the pinned build of TLC" >&2; exit 1; }

out=$(mktemp -d "${TMPDIR:-/tmp}/pcal-states.XXXXXX")
trap 'rm -rf "$out"' EXIT
trap 'exit 1' HUP INT TERM
mkdir "$out/theirs" "$out/ours" "$out/cases" "$out/tlapm" "$out/community" "$out/runs" "$out/java"
tar -xzf "$cache"/tlapm-*.tar.gz -C "$out/tlapm" --strip-components=1 --wildcards '*/library'
unzip -q "$cache"/CommunityModules-deps-*.jar '*.tla' -d "$out/community"
communities=$(ls "$cache"/CommunityModules-deps-*.jar)

# Adds a model to both sides: the module $1, the constants and properties in $2, and the definitions $3.
small() {
  for side in theirs ours; do
    folder=$out/$side/specifications/$(dirname "$1")
    printf -- '---- MODULE Small%s ----\nEXTENDS %s\n%b\n====\n' "$(basename "$1")" "$(basename "$1")" "${3:-}" > "$folder/Small$(basename "$1").tla"
    printf '%b\n' "$2" > "$folder/Small$(basename "$1").cfg"
  done
}
cp -r "$examples/specifications" "$out/theirs"
cp -r "$examples/specifications" "$out/ours"

small byzpaxos/PConProof "SPECIFICATION Spec\nINVARIANTS TypeOK PAccInv P1bInv P1cInv P2aInv\nCONSTANTS bb = 0 QQ = {a1, a2}
Value = {v1} Acceptor = {a1, a2, a3} Quorum = {{a1, a2}, {a1, a3}, {a2, a3}} Ballot = {0, 1} None = None"
small byzpaxos/BPConProof "SPECIFICATION Spec\nINVARIANT Inv\nCONSTRAINT Bound\nCONSTANTS Value = {v1} Acceptor = {a1} FakeAcceptor = {f1}
ByzQuorum = {{a1}, {a1, f1}} WeakQuorum = {{a1}, {a1, f1}} Ballot = {0} None = None" \
  'Bound == Cardinality(bmsgs) < 4'
small dijkstra-mutex/DijkstraMutex "SPECIFICATION Spec\nINVARIANT MutualExclusion\nCONSTANTS Proc = {p1, p2, p3} defaultInitValue = defaultInitValue"
small dijkstra-mutex/DijkstraMutex.toolbox/LSpec-model/DijkstraMutex "SPECIFICATION LSpec\nINVARIANT MutualExclusion\nPROPERTY DeadlockFreedom\nCONSTANTS Proc = {p1, p2} defaultInitValue = defaultInitValue"
small dijkstra-mutex/DijkstraMutex.toolbox/Safety-4-processors/DijkstraMutex "SPECIFICATION Spec\nINVARIANT MutualExclusion\nCONSTANTS Proc = {p1, p2, p3} defaultInitValue = defaultInitValue"
small ewd687a/EWD687aPlusCal "SPECIFICATION Spec\nINVARIANT TypeOK\nCONSTRAINT StateConstraint\nCONSTANTS Node = {n1, n2, n3} initiator = n1 maxMsg = 1 none = none\nCHECK_DEADLOCK FALSE"
small LearnProofs/AddTwo "SPECIFICATION Spec\nINVARIANT TypeOK\nCONSTRAINT Bound" 'Bound == x < 50'
small LoopInvariance/SumSequence "SPECIFICATION Spec\nINVARIANT PCorrect\nPROPERTY Termination\nCONSTANTS Values = {1, 2, 3} Seq <- ShortSeq Int <- SmallInt" \
  'ShortSeq(S) == UNION {[1..size -> S] : size \\in 0..4}\nSmallInt == 0..12'
small N-Queens/QueensPluscal "SPECIFICATION Spec\nCONSTANT N = 4"
small KeyValueStore/KVsnap "SPECIFICATION Spec\nINVARIANTS TypeOK SnapshotIsolation\nPROPERTY Termination\nCONSTANTS Key = {k1, k2} TxId = {t1, t2} NoVal = NoVal"
small MisraReachability/Reachable "SPECIFICATION Spec\nINVARIANTS TypeOK Inv1 Inv2 Inv3 PartialCorrectness\nPROPERTY Termination
CONSTANTS Nodes = {n1, n2, n3} Root = n1 Succ <- SmallSucc Seq <- ShortSeq" \
  'SmallSucc == [n \\in Nodes |-> Nodes \\ {n}]\nShortSeq(S) == UNION {[1..size -> S] : size \\in 0..3}'
small Bakery-Boulangerie/Boulanger "SPECIFICATION Spec\nINVARIANTS MutualExclusion TypeOK Inv\nCONSTRAINT Bound\nCONSTANTS N = 2 Nat <- SmallNat defaultInitValue = defaultInitValue" \
  'SmallNat == 0..3\nBound == \\A one \\in Procs : num[one] < 3'

# The algorithm, and the module with its model.
cat > "$out/models" <<'EOF'
Bakery-Boulangerie/Bakery Bakery-Boulangerie/MCBakery
Bakery-Boulangerie/Boulanger Bakery-Boulangerie/SmallBoulanger
barriers/Barriers barriers/Barriers
byzpaxos/BPConProof byzpaxos/SmallBPConProof
byzpaxos/Consensus byzpaxos/Consensus
byzpaxos/PConProof byzpaxos/SmallPConProof
byzpaxos/VoteProof byzpaxos/VoteProof
chang_roberts/ChangRoberts chang_roberts/MCChangRoberts
dag-consensus/Sailfish dag-consensus/TLCSailfish1
dijkstra-mutex/DijkstraMutex dijkstra-mutex/SmallDijkstraMutex
dijkstra-mutex/DijkstraMutex.toolbox/LSpec-model/DijkstraMutex dijkstra-mutex/DijkstraMutex.toolbox/LSpec-model/SmallDijkstraMutex
dijkstra-mutex/DijkstraMutex.toolbox/Safety-4-processors/DijkstraMutex dijkstra-mutex/DijkstraMutex.toolbox/Safety-4-processors/SmallDijkstraMutex
DiningPhilosophers/DiningPhilosophersPCal DiningPhilosophers/DiningPhilosophersPCal
echo/Echo echo/MCEcho
ewd687a/EWD687aPlusCal ewd687a/SmallEWD687aPlusCal
ewd998/EWD998PCal ewd998/EWD998PCal
KeyValueStore/KVsnap KeyValueStore/SmallKVsnap
LearnProofs/AddTwo LearnProofs/SmallAddTwo
LearnProofs/FindHighest LearnProofs/MCFindHighest
LeastCircularSubstring/LeastCircularSubstring LeastCircularSubstring/MCLeastCircularSubstringSmall
locks_auxiliary_vars/Lock locks_auxiliary_vars/Lock
locks_auxiliary_vars/Peterson locks_auxiliary_vars/Peterson
LoopInvariance/BinarySearch LoopInvariance/MCBinarySearch
LoopInvariance/Quicksort LoopInvariance/MCQuicksort
LoopInvariance/SumSequence LoopInvariance/SmallSumSequence
MisraReachability/ParReach MisraReachability/MCParReach
MisraReachability/Reachable MisraReachability/SmallReachable
MultiPaxos-SMR/MultiPaxos MultiPaxos-SMR/MultiPaxos_MC_small
N-Queens/QueensPluscal N-Queens/SmallQueensPluscal
N-Queens/QueensPluscal.toolbox/FourQueens/QueensPluscal N-Queens/QueensPluscal.toolbox/FourQueens/MC
SlushProtocol/Slush SlushProtocol/SlushSmall
TeachingConcurrency/Simple TeachingConcurrency/Simple
TeachingConcurrency/SimpleRegular TeachingConcurrency/SimpleRegular
TLC/TLCMC TLC/TestGraphs
transaction_commit/2PCwithBTM transaction_commit/2PCwithBTM
EOF
cut -d' ' -f1 "$out/models" | LC_ALL=C sort > "$out/listed"
(cd "$examples/specifications" && find . -name '*.tla' -type f -print0 | xargs -0 grep -lE -- '--(fair )?algorithm') |
  sed 's/^\.\///; s/\.tla$//' | LC_ALL=C sort > "$out/found"
cmp "$out/listed" "$out/found" || { echo "the models do not cover every algorithm" >&2; exit 1; }

number=0
while IFS=' ' read -r algorithm _; do
  number=$((number + 1))
  mkdir "$out/cases/$number"
  ln -s "$out/ours/specifications/$algorithm.tla" "$out/cases/$number/Model.tla"
  echo '-label -nocfg -noold Model.tla' > "$out/cases/$number/runs"
done < "$out/models"

mkdir -p "$out/workspace/pkg/pcal" "$out/workspace/pkg/syntax" "$out/workspace/pkg/checkout"
cp "$workspace/workspace.blood" "$out/workspace"
cp "$workspace"/pkg/syntax/*.blood "$out/workspace/pkg/syntax"
cp "$workspace"/pkg/checkout/*.blood "$out/workspace/pkg/checkout"
cp "$package"/*.blood "$out/workspace/pkg/pcal"
cp "$package/oracle/package.blood" "$package/oracle/file_runs_tests.blood" "$out/workspace/pkg/pcal"
(
  cd "$out/workspace/pkg/pcal"
  SEIREI_PCAL_FILES="$out/cases" "$blood" --db "$out/store" test --release file_runs_tests.blood
) > "$out/blood.log" 2>&1 &
ours=$!
java=${JAVA:-java}
cut -d' ' -f1 "$out/models" | xargs -P "$jobs" -I{} "$java" -Xmx300m -cp "$jar" pcal.trans -label -nocfg -noold "$out/theirs/specifications/{}.tla" > "$out/trans.log"
wait "$ours" || { tail -30 "$out/blood.log" >&2; exit 1; }
[ "$(grep -l '^accepted$' "$out"/cases/*/results | wc -l)" -eq "$number" ] || { cat "$out"/cases/*/results >&2; exit 1; }

# Runs TLC on the side and model in $1.
cat > "$out/check.sh" <<'EOF'
side=${1%% *}
model=${1#* }
name=$(printf %s "$1" | tr '/ ' '__')
module=$model
case $model in
  MultiPaxos-SMR/MultiPaxos_MC_small) module=MultiPaxos-SMR/MultiPaxos_MC ;;
  LeastCircularSubstring/*) module=LeastCircularSubstring/MCLeastCircularSubstring ;;
  SlushProtocol/*) module=SlushProtocol/Slush ;;
esac
cd "$out/$side"
status=0
# No model takes this long, so a run that does is an error.
timeout 150 "$java" -Xmx1200m -XX:+UseSerialGC -Djava.io.tmpdir="$out/java" -DTLA-Library="$out/tlapm/library" -cp "$jar:$communities" tlc2.TLC \
  -workers 1 -noGenerateSpecTE -seed 1 -fp 0 -metadir "$out/runs/$name.states" \
  -config "$out/$side/specifications/$model.cfg" "$out/$side/specifications/$module.tla" > "$out/runs/$name.log" 2>&1 || status=$?
{
  echo "exit $status"
  grep -E '^Error: |^[0-9]+ states generated, .* distinct|depth of the complete' "$out/runs/$name.log" | tail -4
  sed -n 's/^Finished in \([^ ]*\( [^ ]*s\)*\) at.*/\1/p' "$out/runs/$name.log" > "$out/runs/$name.time"
} > "$out/runs/$name.result"
EOF
export out java jar communities
cut -d' ' -f2 "$out/models" | while IFS= read -r model; do printf 'theirs %s\0ours %s\0' "$model" "$model"; done |
  xargs -0 -P "$jobs" -n 1 sh "$out/check.sh"

different=0
while IFS=' ' read -r algorithm model; do
  name=$(printf %s "$model" | tr '/' '_')
  cmp -s "$out/theirs/specifications/$algorithm.tla" "$out/ours/specifications/$algorithm.tla" && text=same || text=different
  states=$(sed -n 's/^.* states generated, \([0-9]*\) distinct.*/\1/p' "$out/runs/theirs_$name.result" | tail -1)
  verdict=$(head -1 "$out/runs/theirs_$name.result")
  if ! cmp -s "$out/runs/theirs_$name.result" "$out/runs/ours_$name.result" || [ "${states:-0}" -eq 0 ] ||
    [ "$text" != same ]; then
    different=$((different + 1))
    echo "DIFFERENT $algorithm ($model), text $text"
    head -8 "$out/runs/theirs_$name.result" "$out/runs/ours_$name.result"
    grep -m3 -A3 -iE 'error' "$out/runs/ours_$name.log" || :
  else
    echo "same: $algorithm: $verdict, $states distinct states, $(head -1 "$out/runs/ours_$name.time")"
  fi
done < "$out/models"
echo "$number algorithms, $different different"
[ "$different" -eq 0 ]
