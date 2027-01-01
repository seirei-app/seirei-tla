---- MODULE RootInstanceCallAsFact ----
I(x) == INSTANCE Library WITH K <- x
THEOREM T == TRUE
  BY I(1)
====
