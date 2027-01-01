---- MODULE RootInLet ----
VARIABLE x, y
A(n) == LET F(a) == a
            a ## b == n
            I == INSTANCE Plain WITH N <- n
        IN I!Op(n)
====
