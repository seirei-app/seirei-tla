---- MODULE RootRecursiveInCopiedLet ----
VARIABLE x
I == INSTANCE SumInLet WITH v <- x
Op(a) == LET RECURSIVE R(_) R(b) == R(b) IN R(a)
P == Op(x)!1
====
