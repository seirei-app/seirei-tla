---- MODULE Recursive ----
EXTENDS Naturals
RECURSIVE F(_), G(_, _), H
F(n) == IF n = 0 THEN 0 ELSE G(n, n)
G(a, b) == F(a - 1)
H == F(3)
A == LET RECURSIVE R(_) R(n) == IF n = 0 THEN 0 ELSE R(n - 1) IN R(3)
====
