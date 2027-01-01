------------------------- MODULE InitErrorLastValue --------------------------
(* A set in place of a predicate, after every variable has a value.         *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2 /\ y = 2 /\ {1}

Next == UNCHANGED <<x, y>>
==============================================================================
