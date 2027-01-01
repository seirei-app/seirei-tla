---- MODULE Random ----
EXTENDS Integers, TLC
VARIABLE x
Init == x \in 1..3 /\ PrintT(RandomElement(1..1000000))
Next == x' = x
====
