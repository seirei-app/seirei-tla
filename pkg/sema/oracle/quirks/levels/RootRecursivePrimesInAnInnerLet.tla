---- MODULE RootRecursivePrimesInAnInnerLet ----
EXTENDS Naturals
Outer(b) ==
  LET RECURSIVE In(_)
      In(a) == IF a' = 1 THEN 1
        ELSE In(a - 1)
  IN In(b)
====
