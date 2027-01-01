---- MODULE LevelsStepPrimedEnabled ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
P == [][PrintT(<<(ENABLED (x' = 1 /\ L = 1))', (ENABLED (x' = 1 /\ L = 2))', (ENABLED (x' = 1 /\ L = 3))'>>)]_x
====
