---- MODULE CountsInit ----
\* Initial states: duplicates, none at all, and a specification without a next-state relation.
EXTENDS Naturals
VARIABLES x, y

Duplicates == (x = 0 \/ x = 0 \/ x \in {1, 0}) /\ y \in {0, 1}
Empty == x \in {} /\ y = 0
One == x = 0 /\ y = 0

Stay == UNCHANGED <<x, y>>
Never == FALSE /\ UNCHANGED <<x, y>>
Turn == x' = 1 - x /\ y' = y
NoNext == Duplicates
EmptyNoNext == Empty
Fine == x < 2
Nothing == x > 5
Wrong == x # 1
====
