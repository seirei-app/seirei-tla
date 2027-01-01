---- MODULE RootLeadsToAnAction ----
VARIABLE x
Act == x' = 1
Op == x = 1 ~> (
  Act)
====
