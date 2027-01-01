---- MODULE RootInstanceFactNeedsArguments ----
I(x) == INSTANCE Library WITH K <- x
THEOREM T == TRUE
  BY I
====
