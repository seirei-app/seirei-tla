---- MODULE RootPartOfLocal ----
Outer == <<LET J(p) == INSTANCE PartsOfLocals WITH u <- ENABLED p, C <- 1 IN J(1)!P, 1>>
P == Outer!1
A1(q, r) == P!1!J(q)!Plain!1
A2(q, r) == P!1!J(q)!Plain!1!1
A3(q, r) == P!1!J(q)!Plain!1!D(2)
A4(q, r) == P!1!J(q)!Plain!1!D(r)!1
A5(q, r) == P!1!J(q)!Plain!1!D(r)!1!1
A6(q, r) == P!1!J(q)!Plain!1!D(r)!1!e
A7(q, r) == P!1!J(q)!PlainP!1
A8(q, r) == P!1!J(q)!PlainP!1!1
A9(q, r) == P!1!J(q)!PlainP!1!D(r)!1
A10(q, r) == P!1!J(q)!PlainP!1!D(r)!1!1!1
A14(q, r) == P!1!J(q)!OfD1!1
A15(q, r) == P!1!J(q)!Again!1
A16(q, r) == P!1!J(q)!Again!1!1
A17(q, r) == P!1!J(q)!Again!1!f
A18(q, r) == P!1!J(q)!AgainP!1!1
A19(q, r) == P!1!J(q)!AgainP!1!1!1
A20(q, r) == P!1!J(q)!AgainPP!1
A21(q, r) == P!1!J(q)!AgainPP!1!1
A22(q, r) == P!1!J(q)!Outer(r)!1
A23(q, r) == P!1!J(q)!Outer(r)!1!D(r)!1
A24(q, r) == P!1!J(q)!Outer(r)!1!D(1)!1!1
====
