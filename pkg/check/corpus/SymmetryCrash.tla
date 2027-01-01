---- MODULE SymmetryCrash ----
\* Symmetry sets at which TLC crashes, and one that it takes although it is no set of permutations.
EXTENDS Integers, TLC
CONSTANTS a, b, c
VARIABLES x, y
P == {a, b, c}
Init == x = {} /\ y = 0
Next == y < 3 /\ y' = y + 1 /\ \E p \in P : x' = x \cup {p}
Empty == {}
One == {(a :> b @@ b :> a)}
Named == One
Let == LET S == P IN Permutations(S)
Label == label :: Permutations(P)
Wrong == IF TRUE THEN {(a :> b @@ b :> b), (a :> a), (b :> b), (c :> c)} ELSE {}
====
