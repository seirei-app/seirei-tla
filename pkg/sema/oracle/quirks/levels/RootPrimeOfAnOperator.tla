---- MODULE RootPrimeOfAnOperator ----
VARIABLE x
Next(a) == x' = a
Op == {1} \cup
  {Next(1)'}
====
