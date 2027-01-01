---- MODULE AppliesUnderEnabled ----
VARIABLES u, v
Op(F(_)) == ENABLED (F(u) /\ v' = 2)
====
