---- MODULE FunctionArguments ----
F[a \in {1}, b \in {2}] == a
A == F[1, 2]
B == F[<<1, 2>>]
====
