---- MODULE PartsGivenOuter ----
VARIABLE y
J == INSTANCE PartsGiven WITH u <- y
Ob == (y = 0) /\ J!Op(TRUE)!1
Bound == J!Many!(1) /\ (y = 0)
Whole == (y = 0) /\ J!Many!1
====
