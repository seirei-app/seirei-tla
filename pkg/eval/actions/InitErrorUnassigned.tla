------------------------- MODULE InitErrorUnassigned -------------------------
(* A variable that is read before it has a value.                           *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = y + 1 /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
