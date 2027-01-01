---- MODULE RootDefinitionOutsideItsProof ----
THEOREM T == TRUE
<1>1. TRUE
  <2> DEFINE Here == 1
  <2> QED
<1> QED BY DEF Here
====
