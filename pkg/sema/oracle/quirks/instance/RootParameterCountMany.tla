---- MODULE RootParameterCountMany ----
CONSTANT F(_), _##_
VARIABLE x, y
I(N) == INSTANCE Plain
A == I(1, 2)!Op(2)
====
