---- MODULE Uses ----
\* Operators for RootUses. Each call from outside is a use of the instance with a variable u of its own.
EXTENDS Naturals
VARIABLE u
Two == u' = 2 /\ ENABLED (u' = 3)
One == u' = 1 /\ ENABLED (u' = 3)
HasTwo == u = 2 /\ ENABLED (u' = 3)
HasOne == u = 1 /\ ENABLED (u' = 3)
Composed == (u' = 3) \cdot (u = 3 /\ u' = 2)
ComposedOne == (u' = 3) \cdot (u = 3 /\ u' = 1)
Given(p) == ENABLED (p /\ u' = 1)
Call(F(_)) == F(u' = 2) /\ ENABLED (u' = 3)
CallOne(F(_)) == F(u' = 1) /\ ENABLED (u' = 3)
Keep(F(_), q) == F(q)
Beside(p) == p /\ ENABLED (u' = 1)
InLet(p) == LET D == p IN ENABLED (D /\ u' = 1)
Through(p) == Keep(LAMBDA a : ENABLED (a /\ u' = 1), p)
Named(p) == LET D(a) == ENABLED (a /\ u' = 1) IN Keep(D, p)
Mix(p) == u' = 2 /\ ENABLED (p /\ u' = 1)
MixOne(p) == u' = 1 /\ ENABLED (p /\ u' = 1)
Round(F(_), p) == LET D == F(p) IN ENABLED (D /\ u' = 1)
Back(F(_)) == LET D == u' = 1 IN ENABLED (F(D) /\ u' = 1)
First(p) == ENABLED ((p /\ u' = 1) \cdot (u = 1))
Second(q, p) == ENABLED ((q /\ u' = 1) \cdot (p /\ u = 1))
RECURSIVE Down(_, _)
Down(p, n) == IF n = 0 THEN ENABLED (p /\ u' = 1) ELSE Down(p, n - 1)
Fair(p) == WF_u(p /\ u' = 1)
====
