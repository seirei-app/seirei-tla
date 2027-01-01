---- MODULE RootOperatorArgumentLambda ----
VARIABLE x
Apply(a, F(_, _)) == F(a, x')
Op == Apply(1, LAMBDA p, q : p'
  = q)
Bad == Apply(1, LAMBDA p, q : p
  = q')
====
