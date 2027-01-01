---- MODULE SectionNames ----
EXTENDS Naturals
VARIABLE v
RECURSIVE Now(_)
Sum(n) == n
Now(n) == IF n = 0 THEN v ELSE Now(n - 1)
RECURSIVE Same(_)
Same(a) == a
====
