-------------------------- MODULE InitErrorCompare ---------------------------
(* Two values that TLC cannot compare.                                      *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2 /\ x = "a" /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
