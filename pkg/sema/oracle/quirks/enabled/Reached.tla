---- MODULE Reached ----
\* It names x itself, and a module that extends Shared can also give x to u.
EXTENDS Shared, Naturals
VARIABLE u
Apply(F(_), a) == F(a)
Wrapped(G(_), q) == Apply(LAMBDA z : G(z), q)
InLet(G(_), q) == LET D(z) == G(z) IN D(q)
Passed(G(_), q) == LET D(z) == G(z) IN Apply(D, q)
All == <<
  ENABLED (SetShared /\ x' = 2 /\ u' = 1),
  ENABLED (SetShared /\ u' = 2),
  ENABLED (Wrapped(LAMBDA w : w' = 1, u) /\ x' = 2 /\ u' = 3),
  ENABLED (InLet(LAMBDA w : w' = 1, u) /\ x' = 2 /\ u' = 3),
  ENABLED (Passed(LAMBDA w : w' = 1, u) /\ x' = 2 /\ u' = 3)>>
====
