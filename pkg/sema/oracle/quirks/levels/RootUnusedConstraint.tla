---- MODULE RootUnusedConstraint ----
VARIABLE x
Op(a) == LET unused == a' IN a
Use == Op(x)
Bad == Op(x')
====
