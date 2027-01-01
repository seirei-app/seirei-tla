---- MODULE RootCoparameterTooHigh ----
VARIABLE x
Apply(F(_), a) == F(a)
Later(a) == a'
Op == Apply(Later, x) \/ (Apply(Later,
  x'))
====
