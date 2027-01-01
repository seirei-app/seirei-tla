---- MODULE RootRecursiveMixesLevels ----
RECURSIVE High(_)
High(F) == F /\ High([]F)
====
