---------------------------- MODULE InitInstances ----------------------------
(* Initial states from instances, and from a predicate that they get as an  *)
(* argument.                                                                *)
EXTENDS Integers

VARIABLES x, y

I == INSTANCE InstanceTarget WITH u <- x, v <- y, K <- 1
J(k) == INSTANCE InstanceTarget WITH u <- y, v <- x, K <- k
O == INSTANCE InstanceMiddle WITH p <- x, q <- y, M <- 2

Init == \/ I!Init
        \/ \E k \in 2..3 : J(k)!Init
        \/ J(7)!Starts
        \/ O!Inner!Init
        \/ O!At(3)!Init

Next == I!Box
==============================================================================
