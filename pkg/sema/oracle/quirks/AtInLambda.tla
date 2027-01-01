---- MODULE AtInLambda ----
CONSTANT f
Op(F(_)) == F(1)
A == [f EXCEPT ![1] = Op(LAMBDA b : <<b, @>>)]
====
