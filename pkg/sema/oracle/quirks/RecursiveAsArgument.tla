---- MODULE RecursiveAsArgument ----
RECURSIVE F(_)
Apply(Op(_), a) == Op(a)
F(a) == Apply(F, a)
====
