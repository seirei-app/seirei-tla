---- MODULE RootPlusThroughInnerName ----
---- MODULE Inner ----
EXTENDS Naturals
====
I == INSTANCE Inner
C == I!+(1, 2)
====
