---- MODULE Functions ----
EXTENDS Naturals
F[n \in Nat] == IF n = 0 THEN 1 ELSE n * F[n - 1]
G[n \in Nat] == n
H == <<F[3], G[3], G>>
====
