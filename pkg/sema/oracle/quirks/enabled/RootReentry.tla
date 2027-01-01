---- MODULE RootReentry ----
VARIABLE x
---- MODULE M ----
VARIABLE u
Can == u' = 2 /\ ENABLED (u' = 3)
Given(p) == ENABLED (p /\ u' = 1)
====
I == INSTANCE M WITH u <- x
Entered == I!Given(I!Can)
====
