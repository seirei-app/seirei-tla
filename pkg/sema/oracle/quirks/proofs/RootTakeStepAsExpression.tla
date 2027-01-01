---- MODULE RootTakeStepAsExpression ----
THEOREM T == TRUE
<1>1. TAKE x \in {1}
<1>2. TRUE /\ (
  <1>1)
<1> QED BY <1>1
====
