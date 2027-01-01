---- MODULE RootOperatorParameter ----
CONSTANT N, _##_
VARIABLE x, y
I(F(_)) == INSTANCE Plain
G(a) == a
A == I(G)!Op(2)
B == I(LAMBDA a : <<a>>)!Op(2)
====
