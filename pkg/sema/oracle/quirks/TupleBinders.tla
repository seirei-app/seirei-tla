---- MODULE TupleBinders ----
CONSTANT S
A == \E <<a, b>> \in S, c \in S : a = b /\ b = c
B == {<<a, b>> \in S : a = b}
C == {<<a, b, c>> : <<a, b>> \in S, c \in S}
D == [<<a, b>> \in S |-> a]
E == CHOOSE <<a, b>> \in S : a = b
F == CHOOSE <<a, b>> : a = b
G[<<a, b>> \in S, c \in S] == <<a, b, c>>
H[a, b \in S] == <<a, b>>
====
