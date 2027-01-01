---- MODULE RootLabelAsConstant ----
Outer == <<LET J(p) == INSTANCE Parts WITH u <- ENABLED p IN J(1)!Inside, 1>>
P == Outer!1
Part(q) == P!1!J(q)!Labeled!lab
I == INSTANCE PartsConstant WITH G <- Part
====
