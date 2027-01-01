---- MODULE LevelsSplitAction ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
Next == \E i \in {TLCGet("action").name} : x = 0 /\ x' = IF i = "UnnamedAction" THEN 3 ELSE 1
Inv == x # 3
====
