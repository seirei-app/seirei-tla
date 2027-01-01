---- MODULE RootNested ----
CONSTANT N, F(_), _##_
VARIABLE x, y
O == INSTANCE Outer
A == O!I!Op(1)
B == O!Wrap
C == O!I!Fun[2]
====
