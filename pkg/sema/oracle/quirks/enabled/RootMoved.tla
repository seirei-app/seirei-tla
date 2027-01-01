---- MODULE RootMoved ----
\* The pinned checker finds a state for the second part of Same!Recursive, which needs both v' = 1 and
\* v' = 2. It also answers FALSE for every \cdot here, as in RootComposed.
EXTENDS Naturals, TLC
VARIABLE x
Same == INSTANCE Moved WITH u <- x, v <- x
Next1 == INSTANCE Moved WITH u <- x + 1, v <- x
Prime(a) == a' = 1
SameOutside == <<Same!Given(LAMBDA a : a' = 1), Same!Twice(LAMBDA a : a' = 1), Same!Before(LAMBDA a : a' = 1),
  Same!Before(LAMBDA a : a' = 2), Same!After(LAMBDA a : a = 1), Same!After(LAMBDA a : a = 2), Same!Pass(Prime)>>
Next1Outside == <<Next1!Given(LAMBDA a : a' = 1), Next1!Twice(LAMBDA a : a' = 1), Next1!Before(LAMBDA a : a' = 1),
  Next1!Before(LAMBDA a : a' = 2), Next1!After(LAMBDA a : a = 1), Next1!After(LAMBDA a : a = 2), Next1!Pass(Prime)>>
SameLet == <<LET J == INSTANCE Moved WITH u <- x, v <- x IN J!Plain, 1>>
SamePart == SameLet!1
SamePath == <<SamePart!1!J!Plain!1, SamePart!1!J!Plain!2, SamePart!1!J!Composed!1, SamePart!1!J!Composed!2,
  ENABLED SamePart!1!J!Plain!1!1>>
Next1Let == <<LET J == INSTANCE Moved WITH u <- x + 1, v <- x IN J!Plain, 1>>
Next1Part == Next1Let!1
Next1Path == <<Next1Part!1!J!Plain!1, Next1Part!1!J!Plain!2, Next1Part!1!J!Composed!1, Next1Part!1!J!Composed!2,
  ENABLED Next1Part!1!J!Plain!1!1>>
Init == x \in 0..2
Next == UNCHANGED x
Inv == /\ PrintT(ToString(<<"Same", x, Same!Recursive, SameOutside, SamePath>>))
====
