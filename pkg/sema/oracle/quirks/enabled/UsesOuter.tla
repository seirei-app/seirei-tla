---- MODULE UsesOuter ----
\* An instance inside an instance. The text of this module uses J twice.
EXTENDS Naturals
VARIABLE y
J == INSTANCE Uses WITH u <- y
Own == J!Given(J!Two)
OwnOne == J!Given(y' = 2 /\ J!One)
Give(p) == ENABLED (p /\ y' = 1)
====
