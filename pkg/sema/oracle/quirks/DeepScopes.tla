---- MODULE DeepScopes ----
A(a) == LET B(b) == LET C(c) == <<a, b, c>> IN C(b) IN B(a)
====
