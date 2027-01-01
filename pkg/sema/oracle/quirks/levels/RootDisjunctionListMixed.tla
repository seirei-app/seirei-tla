---- MODULE RootDisjunctionListMixed ----
VARIABLE x
Op == /\ TRUE
      /\ \/ x' = 1
         \/ <>(x = 1)
====
