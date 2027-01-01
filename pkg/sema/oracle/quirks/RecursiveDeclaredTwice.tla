---- MODULE RecursiveDeclaredTwice ----
RECURSIVE F(_), F(_)
F(a) == 1
====
