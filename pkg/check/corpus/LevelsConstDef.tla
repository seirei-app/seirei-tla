---- MODULE LevelsConstDef ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
Q == [k \in 1..2 |-> L]
QQ == CHOOSE k \in 0..5 : k = L
Inv == PrintT(<<Q, QQ>>)
====
