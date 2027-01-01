---- MODULE SelectorAsOperatorArgumentWrongArity ----
Op(F(_, _)) == F(1, 2)
Pair(a) == <<a, a>>
A == Op(Pair!1)
====
