---- MODULE RootReach ----
\* In each instance x is the value of u, and the instantiated module can also reach x in another way.
EXTENDS Shared, Naturals, TLC
---- MODULE Nested ----
EXTENDS Naturals
VARIABLE u
All == <<
  ENABLED (x' = 1 /\ u' = 2),
  ENABLED (SetShared /\ u' = 2),
  ENABLED (SetShared /\ u' = 2 /\ x' = 2)>>
====
ByExtends == INSTANCE Reached WITH u <- x
ByNesting == INSTANCE Nested WITH u <- x
ByArgument == INSTANCE Taker WITH u <- x
Reach == <<ByExtends!All, ByNesting!All,
  <<ByArgument!Given(x' = 2), ByArgument!Handed(x' = 2), ByArgument!Given(x' = 1 /\ x' = 2)>>>>
Init == x \in 0..2
Next == UNCHANGED x
Inv == PrintT(ToString(<<"Reach", x, Reach>>))
====
