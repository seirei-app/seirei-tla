---- MODULE LevelsStepUnchangedLevel ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
P == [][PrintT(<<UNCHANGED L, ENABLED UNCHANGED <<x, L>>, ENABLED (<<x' = 1>>_L)>>)]_x
====
