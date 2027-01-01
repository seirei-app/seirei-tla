---- MODULE PartsGiven ----
VARIABLE u
Op(p) == (u = 1) /\ p
Many == \E i \in {1, 2} : (u = i) /\ TRUE
====
