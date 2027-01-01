---- MODULE LevelsEnabledProperty ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
A == x < 5 /\ x' = x + 1 /\ L' > 1
Init == x = 0
Next == A
P == [][ENABLED A]_x
====
