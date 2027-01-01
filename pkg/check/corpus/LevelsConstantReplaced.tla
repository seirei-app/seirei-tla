---- MODULE LevelsConstantReplaced ----
EXTENDS Integers, Sequences, FiniteSets, TLC
CONSTANT N
VARIABLE x
L == TLCGet("level") + 1
Init == x = L
Next == x < 4 /\ x' = x + L
Inv == x < 4 /\ PrintT(<<L, N>>)
====
