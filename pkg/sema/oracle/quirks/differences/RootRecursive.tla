---- MODULE RootRecursive ----
VARIABLE x
---- MODULE M ----
VARIABLES u, v
RECURSIVE Go(_)
Go(p) == ENABLED p /\ Go(p)
Can == Go(u' = 1)
====
I == INSTANCE M WITH u <- x, v <- x
====
