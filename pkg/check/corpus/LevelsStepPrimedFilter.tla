---- MODULE LevelsStepPrimedFilter ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
P == [][PrintT(<<{k \in 0..9 : k = L}', 2 \in {k \in Nat : k = L}', 3 \in ({k \in Nat : k = L})'>>)]_x
====
