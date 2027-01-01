---- MODULE LabelInRecursiveFunction ----
F[n \in {1}] == lab(n) :: F[n]
A == F!lab(1)
B == F!(1)
C == F!1
====
