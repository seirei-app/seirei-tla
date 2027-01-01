----------------------------- MODULE SplitFails ------------------------------
(* Next contains a number, so TLC fails before it makes the actions.        *)
VARIABLE x
Init == x = 0
Next == x' = 1 \/ 5
==============================================================================
