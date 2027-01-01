---- MODULE RootMixedFactUse ----
VARIABLE v
THEOREM State == v
THEOREM Fact == v' = 1
Use == Fact /\ [](State)
====
