---- MODULE RootCaseInCase ----
VARIABLE x
THEOREM T == []x
<1>1. CASE TRUE
  <2>1. CASE ((x)) BY <1>1
  <2> QED
<1> QED OBVIOUS
====
