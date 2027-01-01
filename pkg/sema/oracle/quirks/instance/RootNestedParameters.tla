---- MODULE RootNestedParameters ----
CONSTANT F(_), _##_
VARIABLE x, y
O(M) == INSTANCE OuterParameters
A == O(1)!I(2)!Op(3)
====
