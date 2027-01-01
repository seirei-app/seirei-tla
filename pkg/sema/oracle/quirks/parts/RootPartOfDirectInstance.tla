---- MODULE RootPartOfDirectInstance ----
VARIABLE x
J(p) == INSTANCE Parts WITH u <- ENABLED p
Inside(q) == J(q)!Inside!1
Called(q) == J(q)!Called!1
Labeled(q) == J(q)!Labeled!lab
Global(q) == J(q)!Global!1
InLet(q) == LET K == INSTANCE Parts WITH u <- ENABLED q IN K!Inside!1
InLetWhole(q) == LET K == INSTANCE Parts WITH u <- ENABLED q IN K!Inside
InLetPassed(q) == LET K(p) == INSTANCE Parts WITH u <- p IN K(ENABLED q)!Inside!1
====
