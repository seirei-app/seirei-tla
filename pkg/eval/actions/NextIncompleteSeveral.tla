------------------------ MODULE NextIncompleteSeveral ------------------------
(* Several variables have no value in a next state. Next is one action, and *)
(* the message does not name it.                                            *)
VARIABLES y, z, x
Init == x = 0 /\ y = 0 /\ z = 0
Next == z' = 1 /\ x = 0
==============================================================================
