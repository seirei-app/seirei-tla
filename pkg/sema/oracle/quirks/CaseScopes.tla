---- MODULE CaseScopes ----
A(x) == CASE \E y \in {1} : y = x -> x [] \E y \in {2} : y = x -> x
====
