-------------------------- MODULE InitIncompleteAll --------------------------
(* Two initial states without values for some variables.                    *)
EXTENDS Integers

VARIABLES x, y
VARIABLE z

Init == \/ x = 1 /\ y = {"text"} /\ z \in {}
        \/ y = {"text"}
        \/ TRUE

Next == UNCHANGED <<x, y>>
==============================================================================
