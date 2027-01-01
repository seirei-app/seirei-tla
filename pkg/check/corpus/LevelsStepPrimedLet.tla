---- MODULE LevelsStepPrimedLet ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
P == [][PrintT(LET f == [k \in Nat |-> L] g(y) == L + y IN <<f[1], f'[1], g(1), g(1)', g(L'), (LET z == L IN z)'>>)]_x
====
