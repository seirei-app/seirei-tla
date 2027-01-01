---- MODULE SelectorOfTheorem ----
THEOREM T == TRUE /\ FALSE
A == T!1
THEOREM P == ASSUME NEW c, c = 1 PROVE c = 2
B == P
====
