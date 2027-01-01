---- MODULE RootPrimeOfAnActionArgument ----
VARIABLE x
Later(a) == a'
Twice(a) == Later(
  Later(a))
====
