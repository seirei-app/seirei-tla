---- MODULE RootInLetImplicitBound ----
VARIABLE x, y
CONSTANT F(_), _##_
A == \E N \in {1} : LET I == INSTANCE Plain IN I!Op(N)
====
