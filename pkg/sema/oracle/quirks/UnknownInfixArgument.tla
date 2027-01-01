---- MODULE UnknownInfixArgument ----
Op(F(_, _)) == F(1, 2)
A == Op( + )
====
