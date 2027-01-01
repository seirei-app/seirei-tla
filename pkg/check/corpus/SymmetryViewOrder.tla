---- MODULE SymmetryViewOrder ----
\* A VIEW that leaves out a variable. The smallest state depends on the order in which the variables are compared, and
\* that is the order of a hash table with all names of the module.
EXTENDS Integers, Sequences, TLC
CONSTANTS a, b, c
VARIABLES x, late, q
P == {a, b, c}
Full == Permutations(P)
Init == x \in P /\ late \in P /\ q = <<>>
Next == \E p, r \in P : Len(q) < 2 /\ q' = Append(q, p) /\ x' = r /\ late' = x
OnlyX == x
OnlyLate == late
OnlyQ == q
Two == <<late, x>>
Inv == Len(q) < 2 \/ q[1] = q[2] \/ x # late
====
