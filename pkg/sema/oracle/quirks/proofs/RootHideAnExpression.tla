---- MODULE RootHideAnExpression ----
THEOREM T == TRUE
<1>1. TRUE
<1> HIDE <1>1, (TRUE
  /\ FALSE)
<1> QED
====
