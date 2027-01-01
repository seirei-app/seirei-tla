---- MODULE HigherOrderParameterAsArgument ----
Twice(F(_), a) == F(F(a))
Apply(G(_), a) == Twice(G, a)
A == Apply(LAMBDA b : <<b>>, 1)
====
