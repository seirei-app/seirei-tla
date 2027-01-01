---- MODULE Facts ----
VARIABLE v
THEOREM Fact == v' = 1
ASSUME Basic == TRUE
THEOREM State == v
THEOREM Seq == ASSUME NEW a PROVE a = v
====
