---- MODULE RootTemporalNewBound ----
VARIABLE x
THEOREM Named ==
  ASSUME NEW a,
         NEW b \in
           ([]x),
         a = b
  PROVE TRUE
====
