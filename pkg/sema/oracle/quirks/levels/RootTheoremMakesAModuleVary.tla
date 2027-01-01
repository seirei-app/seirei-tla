---- MODULE RootTheoremMakesAModuleVary ----
VARIABLE x
---- MODULE WithTheorem ----
CONSTANT C
THEOREM T == []C
  <1> HAVE TRUE
  <1> QED
====
I == INSTANCE WithTheorem WITH C <- x
====
