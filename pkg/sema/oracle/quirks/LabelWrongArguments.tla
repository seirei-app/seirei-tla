---- MODULE LabelWrongArguments ----
A == \E m \in {1} : lab(m):: m = 1
B == A!lab
====
