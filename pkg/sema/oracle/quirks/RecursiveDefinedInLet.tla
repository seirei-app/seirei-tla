---- MODULE RecursiveDefinedInLet ----
RECURSIVE F(_)
A == LET F(a) == 1 IN F(1)
====
