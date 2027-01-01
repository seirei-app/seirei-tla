---- MODULE LambdaSeesOutside ----
Op(F(_)) == F(1)
A(c) == \E d \in {1} : Op(LAMBDA b : <<b, c, d>>)
====
