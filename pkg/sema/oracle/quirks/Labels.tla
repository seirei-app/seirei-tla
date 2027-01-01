---- MODULE Labels ----
A == lab:: 1
B == A!lab
C(n) == \E m \in {1} : lab(m):: m = n
D == C(1)!lab(2)
E == C(1)!(2)
====
