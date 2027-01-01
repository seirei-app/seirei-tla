---- MODULE LevelsEnabledGuard ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
Next == ENABLED (x' = 0 /\ TLCGet("level")' = 1) /\ x < 4 /\ x' = x + 1
Inv == x # 3
====
