---- MODULE RootPartAsConstant ----
\* Part is not Leibniz because of the ENABLED, so it cannot replace a constant operator.
Outer == <<LET J(p) == INSTANCE Parts WITH u <- ENABLED p IN J(1)!Inside, 1>>
P == Outer!1
Part(q) == P!1!J(q)!Inside!1
I == INSTANCE PartsConstant WITH G <- Part
====
