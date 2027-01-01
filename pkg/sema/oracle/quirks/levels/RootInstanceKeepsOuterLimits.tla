---- MODULE RootInstanceKeepsOuterLimits ----
CONSTANT N
---- MODULE Inner ----
VARIABLE v
Op == <<N, 1>>
Changes == v'
====
INSTANCE Inner WITH v <- 1
====
