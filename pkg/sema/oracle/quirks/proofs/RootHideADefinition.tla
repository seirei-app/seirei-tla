---- MODULE RootHideADefinition ----
ASSUME A == TRUE
Op(a) == a
HIDE A, Op(
  1)
====
