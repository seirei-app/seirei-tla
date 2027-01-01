---- MODULE RootParameters ----
CONSTANT F(_), _##_
VARIABLE x, y
I(N) == INSTANCE Plain
J(a, b) == INSTANCE Plain WITH N <- <<a, b>>
A == I(1)!Op(2)
B == J(1, 2)!Op(3)
C(p) == I(p)!Fun[p]
D == I(1)!Next
====
