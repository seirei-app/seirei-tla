------------------------- MODULE InitErrorDefinition -------------------------
(* A constant definition that is no predicate.                              *)
EXTENDS Integers

VARIABLES x, y
Five == 5

Init == \/ x = 1 /\ y = 1
        \/ Five /\ x = 2 /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
