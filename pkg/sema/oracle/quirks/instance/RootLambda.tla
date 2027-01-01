---- MODULE RootLambda ----
VARIABLE z
I == INSTANCE Plain WITH N <- 1, F <- LAMBDA a : <<a, z>>, ## <- LAMBDA a, b : a, x <- z, y <- z
A == I!Op(1)
====
