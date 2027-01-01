---- MODULE RootPickStepAsExpression ----
THEOREM T == TRUE
<1>1. PICK x \in {1} : TRUE
<1>2. TRUE /\ (
  <1>1)
<1> QED BY <1>1
====
