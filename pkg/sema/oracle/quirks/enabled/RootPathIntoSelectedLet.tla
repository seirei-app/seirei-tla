---- MODULE RootPathIntoSelectedLet ----
VARIABLE x
---- MODULE M ----
VARIABLE u
Op == <<u, 1>>
====
K == INSTANCE M WITH u <- x
A == LET J == INSTANCE M WITH u <- {x} IN J!Op
B == A!:
C == B!1!J!Op!1
====
