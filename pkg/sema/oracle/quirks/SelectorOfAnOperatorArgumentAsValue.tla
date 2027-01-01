---- MODULE SelectorOfAnOperatorArgumentAsValue ----
Op(F(_)) == F(1)
Id(a) == a
A == Op(Id)
B == A!1
====
