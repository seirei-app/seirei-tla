---- MODULE LevelsSplitMiss ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
Next == \E i \in TLCGet("level")..2 : x < 10 /\ x' = 10 * x + i
Inv == x # 11
====
