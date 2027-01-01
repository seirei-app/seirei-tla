---- MODULE RootFactLevels ----
CONSTANT C
VARIABLE x
ASSUME A == C
THEOREM T == []x
AXIOM B == C /\ A
Use == T /\ A
I == INSTANCE Facts WITH v <- x
UseI == I!Fact
Mixed == [](I!State)
N(a) == INSTANCE Facts WITH v <- a
UseN == N(x)!Fact
====
