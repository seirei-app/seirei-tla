--------------------------- MODULE InitIncomplete ----------------------------
(* An initial state without a value for one variable, between complete      *)
(* ones.                                                                    *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2
        \/ x = 3 /\ y = 1

Next == UNCHANGED <<x, y>>
==============================================================================
