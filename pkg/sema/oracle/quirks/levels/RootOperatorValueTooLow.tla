---- MODULE RootOperatorValueTooLow ----
VARIABLE x
Good == INSTANCE PrimesItsArgument WITH y <- x, F <- LAMBDA a : {a}
Bad == INSTANCE PrimesItsArgument WITH y <- x,
  F <- LAMBDA a : a'
====
