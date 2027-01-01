---- MODULE SelectorOfAction ----
VARIABLE x
A == x' = 1 /\ UNCHANGED x
B == <<A!1, A!2, A!1!1>>
====
