---- MODULE RootValueInLetTooHigh ----
VARIABLE x
Op(a) == LET One == 1
             I == INSTANCE Shifts WITH
                    v <- a'
         IN I!Next
====
