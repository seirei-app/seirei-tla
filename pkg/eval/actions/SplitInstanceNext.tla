-------------------------- MODULE SplitInstanceNext --------------------------
(* Next is only a definition of an INSTANCE.                                *)
VARIABLES x, y
I == INSTANCE InstanceTarget WITH u <- x, v <- y, K <- 1
Init == I!Init
Next == I!Next
==============================================================================
