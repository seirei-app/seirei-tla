------------------------ MODULE InitErrorAppliedValue ------------------------
(* A function whose value is no predicate.                                  *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ <<1, 2>>[1] /\ x = 2 /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
