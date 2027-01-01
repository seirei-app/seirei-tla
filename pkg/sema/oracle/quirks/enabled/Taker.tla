---- MODULE Taker ----
EXTENDS Naturals
VARIABLE u
Given(p) == ENABLED (p /\ u' = 1)
Handed(p) == Given(p)
====
