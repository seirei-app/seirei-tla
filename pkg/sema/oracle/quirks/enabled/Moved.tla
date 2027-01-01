---- MODULE Moved ----
\* Arguments that ENABLED and \cdot bind only in the body of the operator that gets them.
EXTENDS Naturals
VARIABLES u, v
RECURSIVE Go(_, _)
Go(p, n) == IF n = 0 THEN ENABLED (p /\ v' = 2) ELSE Go(p, n - 1)
RECURSIVE Mid(_, _)
Mid(p, n) == IF n = 0 THEN ENABLED ((u' = 1 /\ v' = 2) \cdot (p /\ u' = v /\ v' = v)) ELSE Mid(p, n - 1)
Given(F(_)) == ENABLED (F(u) /\ v' = 2)
Twice(F(_)) == ENABLED (F(u) /\ u' = 2)
Before(F(_)) == ENABLED ((F(u) /\ v' = 2) \cdot (u = 1 /\ v = 2 /\ u' = v /\ v' = v))
After(F(_)) == ENABLED ((u' = 1 /\ v' = 2) \cdot (F(u) /\ u' = v /\ v' = v))
Pass(G(_)) == Given(G)
Recursive == <<Go(u' = 1, 1), Go(u' = 1 /\ v' = 1, 1), Mid(u = 1 /\ v = 2, 1), Mid(u = v, 1)>>
Plain == <<ENABLED (u' = 1 /\ v' = 2), ENABLED (u' = 1 /\ u' = 2)>>
Composed == <<
  ENABLED ((u' = 1 /\ v' = 2) \cdot (u # v /\ u' = v /\ v' = v)),
  ENABLED ((u' = 1 /\ v' = 2) \cdot (u = v /\ u' = v /\ v' = v))>>
====
