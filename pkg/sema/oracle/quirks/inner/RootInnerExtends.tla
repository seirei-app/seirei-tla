---- MODULE RootInnerExtends ----
---- MODULE Inner ----
EXTENDS Naturals, Shared
A == 1 + 2
B == From
====
INSTANCE Inner
C == A
====
