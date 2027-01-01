---- MODULE RootPathAsDefinition ----
a + b == <<a, b>>
Op == 1 + 2
THEOREM T == TRUE
  BY DEF Op!1
====
