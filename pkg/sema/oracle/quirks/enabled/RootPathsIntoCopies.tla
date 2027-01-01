---- MODULE RootPathsIntoCopies ----
\* Paths into what an INSTANCE in a LET made, after another path selected that LET.
EXTENDS Naturals
CONSTANT k
VARIABLES x, y
---- MODULE Inner ----
EXTENDS Naturals
CONSTANT c
VARIABLE w
Op(a) == <<w, c, {a, w + c}, ENABLED (w' = a), lab :: <<w, a>>, LET D(z) == <<z, w, c>> IN D(a)>>
====
---- MODULE Middle ----
EXTENDS Naturals
CONSTANT d
VARIABLES u, v
J(n) == INSTANCE Inner WITH w <- u + n, c <- d
Own == <<LET K == INSTANCE Inner WITH w <- {u, v}, c <- {d} IN <<K!Op(u), K!Op(d)>>, J(d)!Op(v)>>
Part == Own!1
====
Outer == <<LET I(m) == INSTANCE Middle WITH u <- x + m, v <- x, d <- k
               L == INSTANCE Middle WITH u <- {x}, v <- x, d <- k
           IN <<I(k)!J(k)!Op(y), L!Own>>, 1>>
P == Outer!1
Value == P!1!I(k)!J(k)!Op(y)!1
Constant == P!1!I(k)!J(k)!Op(y)!2
Sum == P!1!I(k)!J(k)!Op(y)!3
SumPart == P!1!I(k)!J(k)!Op(y)!3!2
Action == P!1!I(k)!J(k)!Op(y)!4!1
Label == P!1!I(k)!J(k)!Op(y)!lab
LabelPart == P!1!I(k)!J(k)!Op(y)!lab!1
LetPart == P!1!I(k)!J(k)!Op(y)!6!D(x)!2
Deep == P!1!L!Own!1
Again == Sum!1
M == INSTANCE Middle WITH u <- x, v <- x, d <- k
Made == M!Part!1!K!Op(x)!3!2
MadeValue == M!Part!1!K!Op(x)!1
====
