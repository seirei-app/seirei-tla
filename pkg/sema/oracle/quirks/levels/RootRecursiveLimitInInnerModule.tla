---- MODULE RootRecursiveLimitInInnerModule ----
---- MODULE Inner ----
RECURSIVE R(_)
R(a) ==
  LET RECURSIVE S(_)
      S(b) == a'
  IN 1
====
====
