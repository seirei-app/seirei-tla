------------------------- MODULE InitErrorQuantifier -------------------------
(* A quantifier over a set that TLC cannot list.                            *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ \E i \in Nat : x = i /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
