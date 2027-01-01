---- MODULE Outer ----
CONSTANT N, F(_), _##_
VARIABLE x, y
I == INSTANCE Plain WITH N <- <<N, N>>
Wrap == I!Op(N)
====
