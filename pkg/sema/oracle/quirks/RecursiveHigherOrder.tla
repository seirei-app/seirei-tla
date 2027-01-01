---- MODULE RecursiveHigherOrder ----
RECURSIVE F(_, _)
F(Op(_), a) == Op(a)
A == F(LAMBDA b : b, 1)
====
