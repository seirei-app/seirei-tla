---- MODULE FactsEnabled ----
\* The level inside of ENABLED, and in a definition under a prime.
EXTENDS Naturals, Sequences, TLC
VARIABLE x
Init == x = 0
L == TLCGet("level")
Next == x < 3 /\ x' = x + L' - L
Inv == PrintT(<<x, L, ENABLED (x < 2 /\ L = 2 /\ x' = 1)>>)
P == [][L' = L + 1 /\ L = x + 1]_x
====
