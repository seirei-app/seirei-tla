---- MODULE LevelsSplitBound ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
A(i) == x < 3 /\ x' = x + i
Next == \E i \in {TLCGet("level")} : A(i)
Inv == x # 4
====
