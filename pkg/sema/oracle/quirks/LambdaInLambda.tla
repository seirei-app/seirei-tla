---- MODULE LambdaInLambda ----
Op(F(_)) == F(1)
A == Op(LAMBDA a : Op(LAMBDA b : <<a, b>>))
====
