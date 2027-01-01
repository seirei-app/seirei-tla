---- MODULE SelectorAsOperatorArgument ----
Op(F(_)) == F(1)
Pair(a) == <<a, a>>
A == Op(Pair!1)
B == Op(Pair!:)
====
