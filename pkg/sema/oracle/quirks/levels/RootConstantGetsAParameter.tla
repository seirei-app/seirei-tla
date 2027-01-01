---- MODULE RootConstantGetsAParameter ----
VARIABLE x
I(a) == INSTANCE Both WITH C <- a, v <- x
Op == I(1)!Op
Bad == I(
  x)!Op
====
