---- MODULE RootOperatorParameterForVariable ----
---- MODULE Inner ----
VARIABLE u
Op == u
====
A(u(_)) == LET I == INSTANCE Inner IN u(1)
J(u) == INSTANCE Inner
====
