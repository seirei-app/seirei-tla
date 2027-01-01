---- MODULE RootLambdaArity ----
VARIABLE z
I == INSTANCE Plain WITH N <- 1, F <- LAMBDA a, b : a, ## <- LAMBDA a, b : a, x <- z, y <- z
====
