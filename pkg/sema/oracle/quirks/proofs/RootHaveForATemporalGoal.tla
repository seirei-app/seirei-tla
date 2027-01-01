---- MODULE RootHaveForATemporalGoal ----
VARIABLE x
THEOREM T == TRUE
<1>1. []x
  <2> HAVE (x = 1
    )
  <2> QED
<1> QED
====
