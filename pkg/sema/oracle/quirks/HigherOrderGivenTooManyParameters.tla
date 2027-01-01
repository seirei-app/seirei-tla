---- MODULE HigherOrderGivenTooManyParameters ----
Op(F(_), a) == F(a)
G(a, b) == a
A == Op(G, 1)
====
