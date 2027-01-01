---- MODULE RootOperatorArgumentTooLow ----
VARIABLE x
Apply(F(_)) == F(x')
Later(a) == a'
Op == {1,
  (Apply(Later))}
====
