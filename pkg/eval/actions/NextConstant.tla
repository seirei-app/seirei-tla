---------------------------- MODULE NextConstant -----------------------------
(* Next is a constant definition, and TLC refuses it before it starts.      *)
VARIABLE x
Init == x = 0
Never == FALSE
Next == Never
==============================================================================
