---- MODULE LevelsSplitHidesViolation ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
CONSTANT_ == TLCGet("level")
A(i) == x < 9 /\ x' = x + i
Next == \E i \in {k \in 1..2 : k >= CONSTANT_} : A(i)
Inv == x # 5
====
