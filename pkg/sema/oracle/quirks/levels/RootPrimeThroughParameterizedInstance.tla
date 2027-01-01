---- MODULE RootPrimeThroughParameterizedInstance ----
VARIABLE x
I(a) == INSTANCE Shifts WITH v <- a
Op == I(x)!Next
Bad == I(x)!Later(1) \/ I(1)!Later(
  x')
====
