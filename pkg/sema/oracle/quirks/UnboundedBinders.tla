---- MODULE UnboundedBinders ----
A == \E a, b : a = b
B == \A a : a = a
C == CHOOSE a : a = a
D == CHOOSE a \in {1} : a = a
====
