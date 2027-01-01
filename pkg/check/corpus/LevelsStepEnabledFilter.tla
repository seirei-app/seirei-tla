---- MODULE LevelsStepEnabledFilter ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
P == [][PrintT(<<ENABLED (x' \in {k \in 0..9 : k = L'}), ENABLED (x' = 1 /\ 1 \in {k \in Nat : k = L'}), ENABLED (x' = 1 /\ UNCHANGED L), ENABLED (x' = 1 /\ [k \in Nat |-> L'][1] = 1)>>)]_x
====
