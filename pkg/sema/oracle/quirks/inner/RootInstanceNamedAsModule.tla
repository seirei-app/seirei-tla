---- MODULE RootInstanceNamedAsModule ----
---- MODULE Inner ----
A == 1
====
Inner == INSTANCE Inner
B == Inner!A
====
