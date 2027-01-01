---- MODULE RootCoparameterPassedOn ----
VARIABLE x
Apply(F(_), a) == F(a)
Twice(G(_), b) == Apply(G, b)
Op == Twice(LAMBDA p : p', x)
Bad == TRUE /\ Twice(LAMBDA p : p',
  x')
====
