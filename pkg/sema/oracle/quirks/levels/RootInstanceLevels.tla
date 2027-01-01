---- MODULE RootInstanceLevels ----
EXTENDS Both
Same == INSTANCE Both
Other == INSTANCE Both WITH C <- 1, v <- C
Two(a, b) == INSTANCE Both WITH C <- a, v <- b
Nest == INSTANCE Nested WITH w <- v
Args == INSTANCE AppliesItsConstant WITH F <- LAMBDA a : {a}, C <- v'
Pass(G(_)) == INSTANCE AppliesItsConstant WITH F <- G
Prime == INSTANCE PrimesItsConstant
Use == /\ Two(1, v)!Op
       /\ Nest!Deep!Next
       /\ Pass(LAMBDA p : p)!Op = 1
====
