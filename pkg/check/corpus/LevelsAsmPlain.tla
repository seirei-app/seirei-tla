---- MODULE LevelsAsmPlain ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
ASSUME PrintT(<<L, TLCEval(L)>>)
====
