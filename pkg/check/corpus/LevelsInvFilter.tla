---- MODULE LevelsInvFilter ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
I == PrintT(<<{k \in 0..9 : k = L}, 2 \in {k \in Nat : k = L}, [k \in Nat |-> L][3]>>)
====
