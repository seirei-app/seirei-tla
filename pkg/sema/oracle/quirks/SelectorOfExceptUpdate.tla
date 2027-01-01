---- MODULE SelectorOfExceptUpdate ----
CONSTANT f
A == [f EXCEPT ![1] = 2]
B == A!2
====
