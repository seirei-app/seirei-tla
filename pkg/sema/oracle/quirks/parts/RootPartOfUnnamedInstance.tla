---- MODULE RootPartOfUnnamedInstance ----
VARIABLE x
I == INSTANCE PartsBetween WITH v <- ENABLED x
Inside == I!Inside!1
Labeled == I!Labeled!lab
Global == I!Global!1
Path == I!Path
Path2 == I!Path2
Outer == <<LET J(p) == INSTANCE PartsBetween WITH v <- ENABLED p IN J(1)!Inside, 1>>
P == Outer!1
Inside2(q) == P!1!J(q)!Inside!1
Labeled2(q) == P!1!J(q)!Labeled!lab
Path3(q) == P!1!J(q)!Path
====
