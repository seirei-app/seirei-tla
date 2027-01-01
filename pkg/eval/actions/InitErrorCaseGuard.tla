------------------------- MODULE InitErrorCaseGuard --------------------------
(* A condition of a CASE that is no predicate.                              *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ CASE 5 -> x = 2 [] OTHER -> x = 3

Next == UNCHANGED <<x, y>>
==============================================================================
