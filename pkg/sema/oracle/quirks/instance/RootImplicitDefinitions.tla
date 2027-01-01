---- MODULE RootImplicitDefinitions ----
N == 1
F(a) == a
a ## b == <<a, b>>
VARIABLE x
y == x
I == INSTANCE Plain
A == <<I!Op(1), I!Fun[1], I!Next>>
====
