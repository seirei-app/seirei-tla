---- MODULE RootInstanceOfInner ----
CONSTANT c
---- MODULE Inner ----
CONSTANT d
V == <<c, d>>
====
I(d) == INSTANCE Inner
A == I(c)!V
====
