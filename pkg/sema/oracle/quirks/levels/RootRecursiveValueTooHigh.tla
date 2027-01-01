---- MODULE RootRecursiveValueTooHigh ----
VARIABLE x
RECURSIVE R(_)
R(a) == LET I == INSTANCE ConstantAndVariable
                   WITH C <- R(1), v <- x
        IN x
====
