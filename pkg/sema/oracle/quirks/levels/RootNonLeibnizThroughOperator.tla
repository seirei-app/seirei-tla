---- MODULE RootNonLeibnizThroughOperator ----
Id(F(_), a) == F(a)
Possible(a) == Id(LAMBDA b : ENABLED b, a)
I == INSTANCE AppliesItsConstant WITH F <- Possible, C <- 1
====
