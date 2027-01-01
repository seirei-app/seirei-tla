---- MODULE LevelsStepPrimedFunction ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
P == [][PrintT(<<[k \in 1..2 |-> L]', ([k \in Nat |-> L])'[3], [k \in 1..2 |-> L'], [k \in Nat |-> L'][4]>>)]_x
====
