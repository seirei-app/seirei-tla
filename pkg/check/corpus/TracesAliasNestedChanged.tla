---- MODULE TracesAliasNestedChanged ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
Init == x = 0
Al == [x |-> x, r |-> [[a |-> 1, b |-> 2] EXCEPT !.a = 3], s |-> [b |-> 1, a |-> 2], t |-> CHOOSE q \in [a : 0..1, b : {2}] : q.a = 1, v |-> TLCEval([b |-> 1, a |-> 2])]
Next == x < 2 /\ x' = x + 1
Inv == x # 2
====
