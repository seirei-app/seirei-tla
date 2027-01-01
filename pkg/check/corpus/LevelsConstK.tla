---- MODULE LevelsConstK ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
CONSTANT N
Init == x = 0
Next == x < 3 /\ x' = x + 1
Inv == PrintT(<<L, N>>)
====
