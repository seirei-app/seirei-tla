------------------------- MODULE InitErrorEvaluation -------------------------
(* An error while TLC lists the values of a variable. The states before it  *)
(* count.                                                                   *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x \in {2, 3} /\ y = 6 \div (3 - x)

Next == UNCHANGED <<x, y>>
==============================================================================
