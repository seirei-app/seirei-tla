---- MODULE Sets ----
EXTENDS Integers, TLC, FiniteSets
VARIABLE x
Init == x = 0
Next == x' = Cardinality({i \in 1..30 : i # 3})
====
