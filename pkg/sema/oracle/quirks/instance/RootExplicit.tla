---- MODULE RootExplicit ----
G(a) == a
VARIABLE z
I == INSTANCE Plain WITH N <- 1, F <- G, ## <- =, x <- z, y <- <<z, z>>
A == I!Op(1)
====
