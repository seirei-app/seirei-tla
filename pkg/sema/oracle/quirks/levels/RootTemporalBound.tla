---- MODULE RootTemporalBound ----
VARIABLE x
Op == TRUE /\ (\A i \in {1}, j \in []x :
  i = j)
====
