---- MODULE RootLocalUseInLetInstance ----
VARIABLE x
Op(F(_), p) == LET I == INSTANCE LocalUse WITH G <- F, C <- p IN 1
Next(a) == a'
Use ==
  Op(Next, x')
====
