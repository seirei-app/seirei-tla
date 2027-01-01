---- MODULE RootRecursivePrimesItsParameter ----
EXTENDS Naturals
VARIABLE x
RECURSIVE Count(_, _)
Count(n, a) == IF n = 0 THEN 1
  ELSE Count(n - 1, a')
Op == Count(1, x)
====
