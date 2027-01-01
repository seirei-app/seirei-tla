---- MODULE RootNamesInDefinitionClause ----
a + b == <<a, b>>
Op == LET D == 1 IN D
T1 == TRUE
THEOREM T == TRUE
  BY T, Op DEF Op, T, T1
====
