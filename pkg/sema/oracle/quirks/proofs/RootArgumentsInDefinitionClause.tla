---- MODULE RootArgumentsInDefinitionClause ----
I(x) == INSTANCE Library WITH K <- x
THEOREM T == TRUE
  BY DEF I(1)!Op
====
