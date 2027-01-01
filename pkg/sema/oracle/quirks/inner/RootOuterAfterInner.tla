---- MODULE RootOuterAfterInner ----
---- MODULE Inner ----
A == 2
====
A == 1
I == INSTANCE Inner
B == I!A
====
