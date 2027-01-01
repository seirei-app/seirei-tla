---- MODULE Root ----
CONSTANT N
Before == N
---- MODULE Inner ----
VARIABLE x
In == x = Before
Deep == N
====
INSTANCE Inner WITH x <- N
A == In
I == INSTANCE Inner WITH x <- Before
B == I!In
C == I!Deep
====
