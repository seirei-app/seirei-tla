---- MODULE Inner ----
EXTENDS Naturals
VARIABLES u, v
Set(p, n) == p' = n
Both == u' = 1 /\ v' = 2
Can(p) == ENABLED (Set(p, 1) /\ v' = 2)
E1 == ENABLED Both
E2 == ENABLED (Both /\ u' # v')
E3 == ENABLED (u' = 1 /\ UNCHANGED v)
E4 == ENABLED (Set(u, 1) /\ v' = 2)
E5 == ENABLED (u' = u + 1 /\ v' = u /\ u' # v')
E6 == ENABLED (u' = u /\ v' = u /\ u' # v')
E7 == ENABLED [Both]_<<u, v>>
E8 == ENABLED <<Both>>_<<u, v>>
E9 == ENABLED (Both /\ ENABLED (u' = 3 /\ v' = 4))
E10 == ENABLED (u = 1 /\ u' = 0 /\ v' = 0)
All == <<E1, E2, E3, E4, E5, E6, E7, E8, E9, E10>>
Argument == Can(u)
Composed == ENABLED ((u' = u + 1 /\ v' = v) \cdot (u' = u + 1 /\ v' = u /\ u' # v'))
====
