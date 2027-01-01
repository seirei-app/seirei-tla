---- MODULE RootRecursivePrimesInLet ----
RECURSIVE Op(_)
Other(a) == Op(a)
Op(a) == LET next == a' IN
  (IF next = a THEN 1 ELSE Other(a))
====
