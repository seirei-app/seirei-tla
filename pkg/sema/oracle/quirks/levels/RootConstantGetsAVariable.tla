---- MODULE RootConstantGetsAVariable ----
VARIABLE x
LOCAL INSTANCE Both WITH C <- x,
  v <- x
====
