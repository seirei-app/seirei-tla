---- MODULE PartsOfLocals ----
\* Paths into the definitions of a LET that another path selected.
CONSTANT C
VARIABLE u
Outer(a) == <<LET D(b) == <<LET e == <<u, b>> IN <<<<e, a>>, 1>>, 2>> IN D(1), 3>>
P == Outer(1)
Q(a) == Outer(a)!1
DD(a) == Outer(a)!1
Plain == <<LET D(b) == <<LET e == <<u, b>> IN <<<<e, 1>>, 1>>, 2>> IN D(1), 3>>
PlainP == Plain!1
OfD == PlainP!1!D(2)!1
OfD1 == PlainP!1!D(2)!1!1
OfOfD == PlainP!1!D(C)
Again == <<LET f == OfD1 IN <<<<f, u>>, 2>>, 1>>
AgainP == Again!1
AgainPP == AgainP!1!1
====
