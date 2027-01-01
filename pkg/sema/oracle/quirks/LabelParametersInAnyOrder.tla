---- MODULE LabelParametersInAnyOrder ----
A == \E m \in {1}, n \in {2} : lab(n, m):: m = n
B == A!lab(1, 2)
====
