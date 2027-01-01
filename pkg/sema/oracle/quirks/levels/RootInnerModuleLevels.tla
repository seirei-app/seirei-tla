---- MODULE RootInnerModuleLevels ----
CONSTANT K
VARIABLE x
---- MODULE Inner ----
CONSTANT C
VARIABLE y
Op(a) == x' = <<y, a, K, C>>
Out(a) == a' = K
====
I(p) == INSTANCE Inner WITH y <- x, C <- K
J == INSTANCE Inner WITH y <- K, C <- 1
Use == I(1)!Op(2) /\ J!Op(x) /\ J!Out(x)
====
