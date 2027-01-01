---- MODULE RootRecursiveLevels ----
EXTENDS Naturals
VARIABLE x
RECURSIVE Even(_), Odd(_)
Even(n) == IF n = 0 THEN TRUE ELSE Odd(n - 1)
Odd(n) == IF n = 0 THEN x ELSE Even(n - 1)
RECURSIVE Sum(_, _)
Between(a) == Sum(a, x')
Sum(n, a) == LET rest == Sum(n - 1, a)
                 act == x' = 1
             IN IF act THEN rest ELSE a
RECURSIVE f
f[n \in Nat] == IF n = 0 THEN x ELSE f[n - 1]
g[n \in {x}] == IF n = 0 THEN x' ELSE g[n - 1]
h[n \in {x}, m \in {1}] == n
RECURSIVE High(_)
High(F) == []F /\ High(F)
After == Even(1) /\ Sum(1, 2) /\ f[1] = g[1]
====
