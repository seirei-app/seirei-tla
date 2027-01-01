--------------------------- MODULE InitErrorMember ---------------------------
(* A variable in something that is no set.                                  *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2 /\ y \in 5

Next == UNCHANGED <<x, y>>
==============================================================================
