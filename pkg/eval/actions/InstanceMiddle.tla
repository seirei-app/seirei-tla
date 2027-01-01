--------------------------- MODULE InstanceMiddle ----------------------------
(* A module that instantiates another one, for instances of instances.      *)
EXTENDS Integers

CONSTANT M
VARIABLES p, q

Inner == INSTANCE InstanceTarget WITH u <- p, v <- q, K <- M
At(k) == INSTANCE InstanceTarget WITH u <- q, v <- p, K <- k + M
Swap == Inner!Copy
Both == Inner!Flip \/ At(0)!Flip
Step == Inner!Next \/ At(0)!Set(0, M)
==============================================================================
