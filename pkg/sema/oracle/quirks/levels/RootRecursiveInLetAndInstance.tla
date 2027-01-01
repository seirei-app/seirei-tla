---- MODULE RootRecursiveInLetAndInstance ----
EXTENDS Naturals
VARIABLE x
RECURSIVE Op(_)
I == INSTANCE Shifts WITH v <- x
Mid(a) == I!Next \/ Op(a)
Op(a) == LET RECURSIVE In(_)
             In(b) == IF b = a THEN x ELSE In(b) \/ Op(b)
         IN In(1) /\ Mid(1)
Use == I!Next \/ Mid(1)
====
