---- MODULE RecursiveAroundInnerModule ----
RECURSIVE F(_)
---- MODULE Inner ----
B == 1
====
F(a) == 1
I == INSTANCE Inner
A == I!B
====
