---- MODULE TheoremAssumeProve ----
CONSTANT S
THEOREM P == ASSUME NEW a \in S, NEW b, CONSTANT F(_), F(a) = b, NEW VARIABLE v, NEW STATE s, NEW ACTION t, NEW TEMPORAL u
  PROVE a = b /\ v = s /\ t
====
