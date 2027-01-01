---- MODULE RootCoparameterThroughLet ----
VARIABLE x
Apply(F(_), a) == LET G(b) == F(b) IN G(a)
Op == Apply(LAMBDA p : p', x') = 1
====
