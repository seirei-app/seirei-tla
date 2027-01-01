---- MODULE EnabledAndCompose ----
EXTENDS Naturals
VARIABLES u, v
A == u' = u + 1 /\ UNCHANGED v
B == ENABLED A
C == A \cdot A
D == [A]_u /\ <<A>>_<<u, v>>
E == WF_u(A) /\ SF_<<u, v>>(A) /\ [][A]_u /\ <><<A>>_v
F == (B ~> B) /\ (B -+-> B)
====
