---- MODULE RootPrimeThroughInstance ----
VARIABLE x
I == INSTANCE Shifts WITH v <- x
Op == I!Later(x)
Bad == TRUE /\ I!Later(
  x')
====
