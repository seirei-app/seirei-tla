---- MODULE RootPrimeInAStep ----
VARIABLE x
THEOREM T == x
<1>1. x
  <2> DEFINE Later(a) == a'
  <2>1. x = (Later(
         x'))
    OBVIOUS
  <2> QED
<1> QED
====
