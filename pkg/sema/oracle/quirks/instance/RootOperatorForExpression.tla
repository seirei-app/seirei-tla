---- MODULE RootOperatorForExpression ----
VARIABLE z
G(a) == a
I == INSTANCE Plain WITH N <- G, F <- G, ## <- =, x <- z, y <- z
====
