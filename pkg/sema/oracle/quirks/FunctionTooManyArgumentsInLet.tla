---- MODULE FunctionTooManyArgumentsInLet ----
A == LET F[a \in {1}, b \in {2}] == a IN F[1, 2, 3]
====
