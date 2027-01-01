---- MODULE RootTheoremPartOutside ----
THEOREM T == ASSUME NEW x, x = 1 PROVE TRUE
  BY T!2
THEOREM TRUE BY T!2
====
