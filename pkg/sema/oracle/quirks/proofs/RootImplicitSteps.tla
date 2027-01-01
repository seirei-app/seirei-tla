---- MODULE RootImplicitSteps ----
CONSTANT C
THEOREM C
<*> C OBVIOUS
<*> C
  <+> C OBVIOUS
  <*> QED
<*> QED
THEOREM C
PROOF
  <5>1... C
    <8>1. C OBVIOUS
    <8>2. QED BY <8>1
  <5>2. QED BY <5>1
====
