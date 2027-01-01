---- MODULE RootNonLeibnizValue ----
VARIABLE x
Possible(a) == ENABLED (a /\ x' = 1)
Good == INSTANCE AppliesItsConstant WITH F <- LAMBDA a : {a}, C <- 1
Bad ==
  INSTANCE AppliesItsConstant WITH C <- 1, F <- Possible
====
