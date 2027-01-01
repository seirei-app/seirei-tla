--------------------------- MODULE NextIncomplete ----------------------------
(* Next states without values for some variables. Next has several actions, *)
(* and the message names the action.                                        *)
EXTENDS Integers

VARIABLES x, y, z

Init == x = 0 /\ y = 0 /\ z = 0

One(a) == x' = a /\ y' = a
Two == x' \in 0..1
None == x = 0
Some == x' = 1 /\ (y' = 1 \/ z' = 0) /\ UNCHANGED z
Before == (x' = 0 /\ y' = 0 /\ z' = 1) \/ x' = 1

Next == One(1) \/ Two \/ None \/ Some \/ Before \/ (z = 0 /\ x' = 1)
==============================================================================
