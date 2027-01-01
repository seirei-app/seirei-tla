---- MODULE RootRecursiveLambdaValue ----
VARIABLE x
RECURSIVE R
I == INSTANCE AppliesToAVariable WITH F <- LAMBDA a : R, v <- x
R == x /\ I!Op
====
