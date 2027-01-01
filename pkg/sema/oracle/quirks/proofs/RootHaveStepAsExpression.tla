---- MODULE RootHaveStepAsExpression ----
THEOREM T == TRUE
<1>1. HAVE TRUE
<1>2. TRUE /\ (
  <1>1)
<1> QED BY <1>1
====
