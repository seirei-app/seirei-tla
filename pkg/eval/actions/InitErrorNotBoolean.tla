------------------------- MODULE InitErrorNotBoolean -------------------------
(* A number in place of a predicate.                                        *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ 5 /\ x = 2 /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
