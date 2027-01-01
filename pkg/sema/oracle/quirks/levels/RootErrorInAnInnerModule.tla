---- MODULE RootErrorInAnInnerModule ----
VARIABLE x
---- MODULE Inner ----
VARIABLE y
Op == <<y,
  (x')' >>
====
Good == x
====
