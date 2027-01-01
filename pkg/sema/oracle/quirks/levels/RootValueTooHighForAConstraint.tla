---- MODULE RootValueTooHighForAConstraint ----
VARIABLE x
I == INSTANCE PrimesItsConstant WITH C <- x
Bad == INSTANCE PrimesItsConstant WITH
  C <- x'
====
