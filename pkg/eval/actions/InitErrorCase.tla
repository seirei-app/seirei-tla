---------------------------- MODULE InitErrorCase ----------------------------
(* A CASE without a true condition.                                         *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2 /\ CASE x = 3 -> y = 2 [] x = 4 -> y = 3

Next == UNCHANGED <<x, y>>
==============================================================================
