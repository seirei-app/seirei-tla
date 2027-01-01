---- MODULE RootValueSeesOwnScope ----
N == 3
CONSTANT F(_), _##_
VARIABLE x, y
I == INSTANCE Plain WITH N <- N, x <- y, y <- x
A == I!Op(N)
====
