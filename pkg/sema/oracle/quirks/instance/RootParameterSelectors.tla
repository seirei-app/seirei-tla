---- MODULE RootParameterSelectors ----
CONSTANT F(_), _##_
VARIABLE x, y
I(N) == INSTANCE Plain
A == I(5)!Op(1)!1
B == I(5)!Lab!lab!<<
====
