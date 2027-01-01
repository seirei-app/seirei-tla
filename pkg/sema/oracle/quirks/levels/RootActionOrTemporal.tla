---- MODULE RootActionOrTemporal ----
VARIABLE x
Op(a) == a \/ x' = 1 \/ (
  <>a)
====
