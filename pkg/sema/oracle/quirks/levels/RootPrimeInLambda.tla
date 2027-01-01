---- MODULE RootPrimeInLambda ----
VARIABLE x
Apply(F(_), a) == F(a)
Op == Apply(LAMBDA a : (a'
  )', x)
====
