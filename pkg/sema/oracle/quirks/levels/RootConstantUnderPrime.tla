---- MODULE RootConstantUnderPrime ----
VARIABLE x
---- MODULE Primed ----
CONSTANT C
Op == C'
====
I == INSTANCE Primed WITH C <- 1
J ==
  INSTANCE Primed WITH C <- x
====
