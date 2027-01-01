---- MODULE RootRecursiveLevelIsTooHigh ----
EXTENDS Naturals
VARIABLE x
RECURSIVE Up(_), Down(_)
Up(n) == IF n = 0 THEN x ELSE Down(n - 1)
Down(n) == IF n = 0 THEN x' ELSE Up(n - 1)
Op == (Up(1)
  )'
====
