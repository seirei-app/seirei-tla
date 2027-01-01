-------------------------- MODULE InitErrorFunction --------------------------
(* TLC builds a function with a finite domain, and that fails when its body *)
(* gives a value to a variable.                                             *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ [i \in 1..2 |-> x = i /\ y = 2][1]

Next == UNCHANGED <<x, y>>
==============================================================================
