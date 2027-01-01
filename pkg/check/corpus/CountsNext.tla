---- MODULE CountsNext ----
\* Next states: the same one from several actions, loops, and states that are reached on ways of several lengths.
EXTENDS Naturals
VARIABLES x, y

Init == x = 0 /\ y = 0
Twice == \/ x' = (x + 1) % 3 /\ y' = y
         \/ x' = (x + 1) % 3 /\ y' = y
Loop == UNCHANGED <<x, y>>
Jump == x = 0 /\ x' \in 1..2 /\ y' \in {0, 1, 1}
Back == y = 1 /\ x' = 0 /\ y' = 0
Several == Twice \/ Loop \/ Jump \/ Back
Grid == (x < 4 /\ x' = x + 1 /\ y' = y) \/ (y < 3 /\ y' = y + 1 /\ x' = x)
Long == \/ x < 9 /\ x' = x + 1 /\ y' = 0
        \/ x = 0 /\ x' = 20 /\ y' = 7
Parameters == \E i \in 1..3, j \in {1, 2} : x' = (x * i + j) % 7 /\ y' = (y + i) % 2
====
