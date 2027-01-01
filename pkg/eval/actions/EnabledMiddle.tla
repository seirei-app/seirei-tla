---------------------------- MODULE EnabledMiddle ----------------------------
(* An instance in an instance for EnabledInstances.                         *)
EXTENDS Integers

VARIABLES p, q
I == INSTANCE EnabledTarget WITH u <- p, v <- q, K <- 1
==============================================================================
