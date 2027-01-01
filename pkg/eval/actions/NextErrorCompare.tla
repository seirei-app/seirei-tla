-------------------------- MODULE NextErrorCompare ---------------------------
(* Two values that TLC cannot compare.                                      *)
EXTENDS Integers

VARIABLE x

Init == x = 0
Next == TRUE /\ (x' = 1 /\ x' = "a")
==============================================================================
