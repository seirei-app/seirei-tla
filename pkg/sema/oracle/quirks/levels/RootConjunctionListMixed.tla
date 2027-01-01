---- MODULE RootConjunctionListMixed ----
VARIABLE x
Op == \/ FALSE
      \/ /\ x' = 1
         /\ x = 2
         /\ []x
      \/ TRUE
====
