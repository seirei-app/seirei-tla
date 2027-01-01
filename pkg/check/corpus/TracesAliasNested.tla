---- MODULE TracesAliasNested ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
R == [k \in {"b", "a"} |-> 1]
Al == [x |-> x, r |-> R, s |-> [b |-> 1, a |-> 2], t |-> [a |-> 1, b |-> 2], u |-> {"b", "a"}]
Next == x < 2 /\ x' = x + 1
Inv == x # 2
====
