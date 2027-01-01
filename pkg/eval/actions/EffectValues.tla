---- MODULE EffectValues ----
(* The same as EffectCounters for functions, sets and `UNCHANGED`. *)
EXTENDS Integers, TLC, Sequences, FiniteSets
VARIABLES x, y, z, step
Reset == step = 0 /\ step' = 1 /\ TLCSet(0, 0)
Bump == TLCSet(0, TLCGet(0) + 1)
Count == IF Bump THEN TLCGet(0) ELSE 0
Now == TLCGet(0)
Init == TLCSet(0, 0) /\ step = 0 /\ x = 1 /\ y = 1 /\ z = 1
Left == step = 0 /\ step' = 1 /\ x' = Now /\ y' = -1 /\ z' = -1
Mapped == Reset /\ x' = {Count : i \in 1..3} /\ y' = 0 /\ z' = 0
Function == Reset /\ x' = [i \in 1..3 |-> Count] /\ y' = x'[2] /\ z' = Now
Lazy == Reset /\ LET f == [i \in Nat |-> Count] IN x' = f[1] /\ y' = f[1] /\ z' = f[2]
LazyArgument(f) == x' = f[1] /\ y' = f[1] /\ z' = Cardinality(DOMAIN f)
Opens == Reset /\ LazyArgument([s \in {1, 2} |-> Count])
Subsets(f) == x' = f[{}] /\ y' = (f = f) /\ z' = <<f[{}], Now>>
Late == Reset /\ Subsets([s \in SUBSET {1} |-> Count])
LateLet == Reset /\ LET f == [s \in SUBSET {1} |-> Count] IN Subsets(f)
LateTwice == Reset /\ LET f == [s \in SUBSET {1} |-> Count] IN x' = (f = f) /\ y' = (f = f) /\ z' = Now
Filtered == Reset /\ x' = {i \in 1..3 : Bump} /\ y' = Now /\ z' = 0
LateFilter(s) == x' = Cardinality(s) /\ y' = Cardinality(s) /\ z' = Now
Filters == Reset /\ LateFilter({i \in SUBSET {1, 2} : Bump})
Kept == Reset /\ LET n == Now IN x' = n /\ Bump /\ y' = n /\ z' = Now
KeptArgument(n) == x' = n /\ Bump /\ y' = n /\ z' = Now
Keeps == Reset /\ KeptArgument(Now)
Outer(n) == LET m == n + 1 IN x' = m /\ Bump /\ y' = m /\ z' = <<n, m>>
Nests == Reset /\ Outer(Now)
NestsSet == Reset /\ LET c == Cardinality({i \in SUBSET {1} : Now = 0}) IN x' = c /\ Bump /\ y' = c /\ z' = 0
Keep == Reset /\ Bump /\ UNCHANGED <<x, y>> /\ z' = Now
KeepValue == Reset /\ x' = x /\ y' = y /\ UNCHANGED (IF Bump THEN x + y ELSE 0) /\ z' = Now
KeepTwice(n) == x' = x /\ y' = y /\ UNCHANGED (n - n) /\ z' = Now
KeepsTwice == Reset /\ KeepTwice(Count)
Boxed == [Reset /\ Bump /\ x' = 1 /\ y' = 1 /\ z' = Now]_<<x, y, z>>
Angled == <<Reset /\ x' = 1 /\ y' = 1 /\ z' = 7>>_(IF Bump THEN z ELSE 0)
AngledTwice(n) == <<x' = 1 /\ y' = 1 /\ z' = 7>>_(n + n + z)
Angles == Reset /\ AngledTwice(Count)
Applied == Reset /\ [i \in 1..2 |-> Bump][1] /\ x' = Now /\ y' = 0 /\ z' = 0
AppliedLazy == Reset /\ [i \in 1..2 |-> Bump /\ x' = i][2] /\ y' = Now /\ z' = 0
Next == Mapped \/ Function \/ Lazy \/ Opens \/ Late \/ LateLet \/ LateTwice \/ Filtered \/ Filters \/ Kept \/ Keeps
        \/ Nests \/ NestsSet \/ Keep \/ KeepValue \/ Left \/ KeepsTwice \/ Boxed \/ Angled \/ Left \/ Angles \/ Left \/ Applied \/ AppliedLazy
====
