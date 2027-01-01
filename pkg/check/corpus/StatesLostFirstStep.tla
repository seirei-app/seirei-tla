---- MODULE StatesLostFirstStep ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
Next == \E i \in TLCGet("distinct")..3 : x' = i
Inv == x # 3
====
