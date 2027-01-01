--------------------------- MODULE InitErrorValue ----------------------------
(* A set in place of a predicate, before every variable has a value.        *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2 /\ {1} /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
