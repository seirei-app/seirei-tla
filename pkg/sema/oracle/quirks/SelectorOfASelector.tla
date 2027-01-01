---- MODULE SelectorOfASelector ----
Conj == /\ TRUE
        /\ FALSE
A == <<Conj!1, 2>>
B == A!1
C == B!1
D == A!1!1
E == C!1
====
