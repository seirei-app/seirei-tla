---- MODULE SelectorOfAnOperatorArgument ----
Op(F(_)) == F(1)
Id(a) == a
A == Op(Id)
C == Op(A!1)
====
