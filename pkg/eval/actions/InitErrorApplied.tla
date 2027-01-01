-------------------------- MODULE InitErrorApplied ---------------------------
(* Something that is no function, with an argument.                         *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ 5[1] /\ x = 2 /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
