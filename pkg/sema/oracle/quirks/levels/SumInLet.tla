---- MODULE SumInLet ----
EXTENDS Naturals
VARIABLE v
Op ==
  LET RECURSIVE Sum(_)
      Sum(n) == IF n = 0 THEN 0 ELSE n + Sum(n - 1)
  IN v = Sum(3)
====
