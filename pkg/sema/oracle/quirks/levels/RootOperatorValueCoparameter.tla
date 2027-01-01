---- MODULE RootOperatorValueCoparameter ----
VARIABLE x
Later(a) == a'
Good == INSTANCE AppliesItsConstant WITH F <- LAMBDA a : {a}, C <- x'
Bad == INSTANCE AppliesItsConstant WITH F <- Later,
  C <- x'
====
