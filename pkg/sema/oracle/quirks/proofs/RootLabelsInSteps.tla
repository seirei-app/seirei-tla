---- MODULE RootLabelsInSteps ----
CONSTANT C
THEOREM T == lab :: C
<1>1. \A x : lab(x) :: x = C
  <2>1. C /\ inner :: TRUE OBVIOUS
  <2> QED BY <2>1!inner
<1> QED BY <1>1!lab(C), T!lab
====
