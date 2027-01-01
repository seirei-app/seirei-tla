---- MODULE RootParameterInLetTooHigh ----
VARIABLE x
Op(a) == LET I == INSTANCE Shifts WITH v <- a
         IN I!Next
Good == Op(x)
Bad == <<Op(x'),
  1>>
====
