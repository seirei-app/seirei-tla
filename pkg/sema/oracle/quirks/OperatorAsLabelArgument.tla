---- MODULE OperatorAsLabelArgument ----
F(a) == \A n \in {1} : lab(n) :: n = a
A == F(1)!lab(SUBSET)
====
