---- MODULE RootConstantModules ----
VARIABLE x
---- MODULE Const ----
CONSTANTS C, D, F(_)
Set(a) == {a, C}
Pair == <<C, D>>
App == F(C) = F(Set(D))
====
---- MODULE HasVariable ----
CONSTANT C
VARIABLE z
Op == C
====
---- MODULE HasAction ----
CONSTANT C
Op == C \/ []C
====
I == INSTANCE Const WITH C <- x, D <- x, F <- LAMBDA a : a
J == INSTANCE HasVariable WITH C <- 1, z <- x
K == INSTANCE HasAction WITH C <- 1
Use == x' = I!Set(x') /\ I!Pair = 1 /\ J!Op
====
