---- MODULE RootPartOfVariable ----
VARIABLE x
CONSTANT k
Outer == <<LET J == INSTANCE Parts WITH u <- ENABLED x IN J!Inside, 1>>
P == Outer!1
Inside == P!1!J!Inside!1
Called == P!1!J!Called!1
Chained == P!1!J!Chained!1
Labeled == P!1!J!Labeled!lab
Global == P!1!J!Global!1
Binder == P!1!J!Binder!(1)
Whole == P!1!J!Whole!1
====
