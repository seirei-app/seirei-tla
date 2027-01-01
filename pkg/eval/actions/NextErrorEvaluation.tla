------------------------- MODULE NextErrorEvaluation -------------------------
(* An error in an operator of Integers after one next state. TLC ends with  *)
(* another status than for most errors.                                     *)
EXTENDS Integers

VARIABLE x

Init == x = 0
Next == TRUE /\ (x' = 1 \/ x' = 1 \div x)
==============================================================================
