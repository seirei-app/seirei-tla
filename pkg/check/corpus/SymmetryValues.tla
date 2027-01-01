---- MODULE SymmetryValues ----
\* Model values inside of each kind of value. The configuration replaces `Make`.
EXTENDS Integers, FiniteSets, Sequences, TLC
CONSTANTS a, b, c, k_1, k_2, k_3
VARIABLES n, v
P == {a, b, c}
K == {k_1, k_2, k_3}
Make(p, q) == p
Full == Permutations(P)
Typed == Permutations(K)
Both == Permutations(P) \cup Permutations(K)
Mixed == Permutations({a, k_1})
Init == n = 0 /\ v = 0
Next == n < 3 /\ n' = n + 1 /\ \E p, q \in P : v' = Make(p, q)
NextTyped == n < 3 /\ n' = n + 1 /\ \E p, q \in K : v' = Make(p, q)
NextBoth == n < 3 /\ n' = n + 1 /\ \E p \in P, q \in K : v' = Make(p, q)
Inv == n < 2 \/ v # Make(c, b)
Last == n < 3
InSet(p, q) == {p, q}
InSets(p, q) == {{p}, {p, q}, {}}
InTuple(p, q) == <<p, n, q>>
InRecord(p, q) == [second |-> q, first |-> p]
AsKeys(p, q) == (p :> 1 @@ q :> 2)
AsValues(p, q) == [i \in 1..2 |-> IF i = 1 THEN p ELSE q]
FromFive(p, q) == [i \in 5..6 |-> IF i = 5 THEN p ELSE {q}]
AsBoth(p, q) == [r \in P |-> IF r = p THEN q ELSE r]
SetKeys(p, q) == ({p} :> q @@ {p, q} :> p)
InLazy(p, q) == SUBSET {p, q}
InFunctions(p, q) == [{p} -> {q, n}]
InProduct(p, q) == {p} \X {q, p}
InFilter(p, q) == {r \in P : r # p /\ r # q}
InQueue(p, q) == Append(IF n = 0 THEN <<>> ELSE v, {p, q})
InDeep(p, q) == [f |-> <<{[g |-> p]}, (q :> {<<p>>})>>]
WithText(p, q) == <<"a", p, TRUE, 1..3>>
ToMixed(p, q) == IF n = 1 THEN {1, "a"} ELSE {p, q}
ToNat(p, q) == IF n = 1 THEN Nat ELSE {p, q}
ToTyped(p, q) == IF n = 1 THEN {k_1, 1} ELSE {p, q}
ToOther(p, q) == IF n = 1 THEN {a, 1} ELSE {p, q}
ToKeys(p, q) == IF n = 1 THEN (1 :> p @@ "a" :> q) ELSE {p, q}
====
