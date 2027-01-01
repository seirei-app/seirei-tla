---- MODULE RootRecursiveLambdaWithInstance ----
VARIABLE x
RECURSIVE R(_)
I(q) ==
  INSTANCE AppliesItsConstantToAnother
    WITH C <- 1, v <- x,
         F <- LAMBDA l :
                LET RECURSIVE S(_)
                    S(p) == p
                    J == INSTANCE AppliesItsConstantToAnother WITH C <- 1, F <- S, v <- x
                IN q
R(z) == x
====
