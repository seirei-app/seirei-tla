----------------------------- MODULE InitErrorIf -----------------------------
(* A condition of an IF that is no predicate.                               *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ IF 5 THEN x = 2 ELSE x = 3

Next == UNCHANGED <<x, y>>
==============================================================================
