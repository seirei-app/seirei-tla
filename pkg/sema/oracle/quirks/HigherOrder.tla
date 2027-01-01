---- MODULE HigherOrder ----
Op(F(_), a) == F(a)
Id(a) == a
CONSTANT C(_)
A == Op(Id, 1)
B == Op(C, 1)
D(G(_)) == Op(G, 2)
E == Op(LAMBDA a : Id(a), 1)
F == Op(SUBSET, {})
H == Op(DOMAIN, <<>>)
====
