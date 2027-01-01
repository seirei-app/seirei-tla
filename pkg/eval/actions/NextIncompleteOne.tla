-------------------------- MODULE NextIncompleteOne --------------------------
(* One variable has no value in a next state. Next is one action, and the   *)
(* message does not name it.                                                *)
VARIABLES x, y
Init == x = 0 /\ y = 0
Next == x' = 1 /\ x = 0
==============================================================================
