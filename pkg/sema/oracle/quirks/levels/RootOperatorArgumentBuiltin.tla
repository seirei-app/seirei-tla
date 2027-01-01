---- MODULE RootOperatorArgumentBuiltin ----
VARIABLE x
Apply(F(_)) == F(x')
Op == Apply(UNCHANGED)
====
