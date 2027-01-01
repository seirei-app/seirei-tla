---- MODULE RecursiveEnabled ----
VARIABLES u, v
RECURSIVE Go(_)
Go(p) == ENABLED p /\ Go(p)
Can == Go(u' = 1)
====
