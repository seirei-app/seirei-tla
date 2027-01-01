---- MODULE RootNewClauseAsFact ----
THEOREM T == ASSUME NEW x, x PROVE x
  BY T!1, T!2, T!3
====
