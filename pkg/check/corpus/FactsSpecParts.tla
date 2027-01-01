---- MODULE FactsSpecParts ----
\* `TLCGet("spec")` of a model with every part, and the fields of the other records.
EXTENDS Naturals, TLC
VARIABLES x, y
Init2 == y = 0
Init == x = 0 /\ Init2
A(n, m) == x' = (x + n) % 3 /\ y' = m
Next == (\E n \in 1..2 : A(n, 5)) \/ (x = 7 /\ UNCHANGED <<x, y>>) \/ FALSE
Spec == Init /\ [][Next]_<<x, y>> /\ WF_x(Next)
Inv == x < 9
P == []Inv /\ [][x' # 99]_x /\ x = 0
C == x < 100
AC == x' < 100
Post == PrintT(TLCGet("spec")) /\ PrintT(DOMAIN TLCGet("stats")) /\ PrintT(DOMAIN TLCGet("config"))
====
