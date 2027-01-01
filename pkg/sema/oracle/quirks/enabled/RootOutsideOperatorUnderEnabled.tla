---- MODULE RootOutsideOperatorUnderEnabled ----
VARIABLE x
---- MODULE Inner ----
VARIABLES u, v
Op(F(_)) == ENABLED (F(u) /\ v' = 2)
====
I == INSTANCE Inner WITH u <- x, v <- x
Harmless == I!Op(LAMBDA a : a = 1)
Primes == I!Op(LAMBDA a : a' = 1)
====
