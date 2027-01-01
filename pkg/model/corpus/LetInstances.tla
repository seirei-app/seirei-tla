----------------------------- MODULE LetInstances -----------------------------
(* An INSTANCE in a LET whose module has a replaced definition. *)
EXTENDS Integers
VARIABLES x, y

Init == x = 0 /\ y = 0
Next == UNCHANGED <<x, y>>
Other == y < x
Apply(op(_), a) == op(a)

Whole == LET I == INSTANCE LetInstancesTarget WITH z <- 1 + 1 IN I!Kept
WholeUse == LET I == INSTANCE LetInstancesTarget WITH z <- 1 + 1 IN I!Use
WholeBoth == LET I == INSTANCE LetInstancesTarget WITH z <- 1 + 1 IN I!Kept /\ I!Use
Split == LET I == INSTANCE LetInstancesTarget WITH z <- 1 + 1 IN []I!Kept
SplitUse == LET I == INSTANCE LetInstancesTarget WITH z <- 1 + 1 IN []I!Use
SplitBoth == LET I == INSTANCE LetInstancesTarget WITH z <- 1 + 1 IN [](I!Kept \/ x = 1)
SplitAll == \A a \in {1, 2} : LET I == INSTANCE LetInstancesTarget WITH z <- a + a IN [](I!Use \/ a = 1)
===============================================================================
