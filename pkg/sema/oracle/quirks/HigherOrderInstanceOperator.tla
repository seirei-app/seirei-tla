---- MODULE HigherOrderInstanceOperator ----
I == INSTANCE Naturals
Op(F(_, _)) == F(1, 2)
A == Op(I!+)
====
