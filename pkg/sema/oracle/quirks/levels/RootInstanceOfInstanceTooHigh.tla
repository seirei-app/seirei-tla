---- MODULE RootInstanceOfInstanceTooHigh ----
VARIABLE x
INSTANCE Nested WITH w <- x
Bad == INSTANCE Nested WITH w <- {
  x'}
====
