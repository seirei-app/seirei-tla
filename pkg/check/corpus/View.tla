---- MODULE View ----
\* A VIEW that leaves something out, prints, depends on the level, or fails, with and without SYMMETRY.
EXTENDS Integers, FiniteSets, Sequences, TLC
CONSTANTS a, b, c
VARIABLES x, y
P == {a, b, c}
Full == Permutations(P)
Init == x = {} /\ y = 0
InitMany == x \in {{p} : p \in P} /\ y \in {0, 2}
Next == \/ \E p \in P : x' = x \cup {p} /\ y' = y
        \/ y' = (y + 1) % 3 /\ x' = x
NextEnds == y < 2 /\ Next
NextFails == Next /\ Assert(y' # 2 \/ x = {}, "no")
Viewed == <<Cardinality(x), y>>
Hidden == x
Constant == 1
LevelView == <<x, y, TLCGet("level")>>
PrintView == IF PrintT(<<"view", x, y, TLCGet("level")>>) THEN <<x, y>> ELSE 0
FactView == IF PrintT(<<TLCGet("distinct"), TLCGet("generated"), TLCGet("queue")>>) THEN <<x, y>> ELSE 0
FirstView == <<y, a \in x>>
ChooseView == IF x = {} THEN y ELSE <<y, CHOOSE p \in x : TRUE>>
LastView == IF x = {} THEN y ELSE <<y, CHOOSE p \in x : \A q \in x : q = p \/ p # a>>
RecordView == [y |-> y, x |-> x]
EnabledView == <<x, ENABLED NextEnds>>
BadView == <<x, IF y = 2 THEN Head(<<>>) ELSE y>>
MixedView == IF y = 2 THEN {1, "a"} ELSE {y}
CompareView == IF y = 2 THEN x = 1 ELSE <<x, y>>
NatView == IF y = 2 THEN Nat ELSE {y}
AssertView == <<x, y, Assert(y < 2, "no")>>
Inv == Cardinality(x) < 2 \/ y # 2
Small == Cardinality(x) < 2
Grows == [][Cardinality(x') < 3]_<<x, y>>
Bound == TLCGet("level") < 5
Cut == Cardinality(x) < 2
Alias == [size |-> Cardinality(x), y |-> y]
AliasAll == [y |-> y, x |-> x', level |-> TLCGet("level")]
AliasFails == [x |-> Assert(y # 1, "alias")]
====
