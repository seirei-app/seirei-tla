---- MODULE HigherOrderNested ----
Op(F(_), a) == F(a)
Twice(F(_), a) == F(a)
A == Op(Op, 1)
====
