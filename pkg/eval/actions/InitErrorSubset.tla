--------------------------- MODULE InitErrorSubset ---------------------------
(* A variable that is a subset of something that is no set.                 *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2 /\ y \subseteq 5

Next == UNCHANGED <<x, y>>
==============================================================================
