---- MODULE SelectionsTarget ----
EXTENDS Naturals
VARIABLES u, v
To(i, j) == u' = i /\ v' = j
Two == To(1, 2) \/ To(2, 1)
Some(n) == \E i \in 0..1 : To(i, n) \/ To(n, i)
Let == LET P(k) == To(k, k) Q == To(4, 4) \/ To(5, 5) IN P(1) \/ Q
====
