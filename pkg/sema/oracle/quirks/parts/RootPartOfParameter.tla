---- MODULE RootPartOfParameter ----
Outer == <<LET J(p) == INSTANCE Parts WITH u <- ENABLED p IN J(1)!Inside, 1>>
P == Outer!1
Inside(q) == P!1!J(q)!Inside!1
InsideBody(q) == P!1!J(q)!Inside!1!1
Called(q) == P!1!J(q)!Called!1
Passed(q) == P!1!J(q)!Passed!1
Chained(q) == P!1!J(q)!Chained!1
Nested(q) == P!1!J(q)!Nested!1
NestedLet(q) == P!1!J(q)!Nested!1!1!1
Labeled(q) == P!1!J(q)!Labeled!lab
Deep(q) == P!1!J(q)!Deep!1!1!1
Global(q) == P!1!J(q)!Global!1
Whole(q) == P!1!J(q)!Whole!:!d
WholeLabel(q) == P!1!J(q)!Whole!lab
Binder(q) == P!1!J(q)!Binder!(1)
Recursive(q) == P!1!J(q)!Recursive!1
Function(q) == P!1!J(q)!Function!1
====
