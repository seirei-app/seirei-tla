---- MODULE RootRaisedLevelInCopiedLet ----
VARIABLE x
Op(a) == LET RECURSIVE R(_) R(p) == <>(LET Q(z) == p IN p) IN R(a)!1!Q(1)
B == Op(1)'
====
