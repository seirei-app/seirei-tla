---- MODULE RootExpanded ----
\* RootInstance without INSTANCE. The shadows su and sv stand for the primed u and v wherever two
\* variables of Inner have the same value, or a value that is not a variable.
EXTENDS Naturals, TLC
VARIABLES x, y, su, sv
Apart == <<
  ENABLED (x' = 1 /\ y' = 2),
  ENABLED (x' = 1 /\ y' = 2 /\ x' # y'),
  ENABLED (x' = 1 /\ UNCHANGED y),
  ENABLED (x' = 1 /\ y' = 2),
  ENABLED (x' = x + 1 /\ y' = x /\ x' # y'),
  ENABLED (x' = x /\ y' = x /\ x' # y'),
  ENABLED [x' = 1 /\ y' = 2]_<<x, y>>,
  ENABLED <<x' = 1 /\ y' = 2>>_<<x, y>>,
  ENABLED (x' = 1 /\ y' = 2 /\ ENABLED (x' = 3 /\ y' = 4)),
  ENABLED (x = 1 /\ x' = 0 /\ y' = 0)>>
ApartArgument == ENABLED (x' = 1 /\ y' = 2)
ApartComposed == ENABLED ((x' = x + 1 /\ y' = y) \cdot (x' = x + 1 /\ y' = x /\ x' # y'))
Same == <<
  ENABLED (su' = 1 /\ sv' = 2),
  ENABLED (su' = 1 /\ sv' = 2 /\ su' # sv'),
  ENABLED (su' = 1 /\ sv' = x),
  ENABLED (su' = 1 /\ sv' = 2),
  ENABLED (su' = x + 1 /\ sv' = x /\ su' # sv'),
  ENABLED (su' = x /\ sv' = x /\ su' # sv'),
  ENABLED ((su' = 1 /\ sv' = 2) \/ (su' = x /\ sv' = x)),
  ENABLED (su' = 1 /\ sv' = 2 /\ <<su', sv'>> # <<x, x>>),
  ENABLED (su' = 1 /\ sv' = 2 /\ ENABLED (su' = 3 /\ sv' = 4)),
  ENABLED (x = 1 /\ su' = 0 /\ sv' = 0)>>
SameArgument == ENABLED (su' = 1 /\ sv' = 2)
Next1 == <<
  ENABLED (su' = 1 /\ x' = 2),
  ENABLED (su' = 1 /\ x' = 2 /\ su' # x'),
  ENABLED (su' = 1 /\ UNCHANGED x),
  ENABLED (su' = 1 /\ x' = 2),
  ENABLED (su' = (x + 1) + 1 /\ x' = x + 1 /\ su' # x'),
  ENABLED (su' = x + 1 /\ x' = x + 1 /\ su' # x'),
  ENABLED ((su' = 1 /\ x' = 2) \/ (su' = x + 1 /\ x' = x)),
  ENABLED (su' = 1 /\ x' = 2 /\ <<su', x'>> # <<x + 1, x>>),
  ENABLED (su' = 1 /\ x' = 2 /\ ENABLED (su' = 3 /\ x' = 4)),
  ENABLED (x + 1 = 1 /\ su' = 0 /\ x' = 0)>>
Init == x \in 0..2 /\ y = 0 /\ su = 0 /\ sv = 0
Next == UNCHANGED <<x, y, su, sv>>
Inv == /\ PrintT(ToString(<<"Apart", x, Apart, ApartArgument, ApartComposed>>))
       /\ PrintT(ToString(<<"Same", x, Same, SameArgument>>))
       /\ PrintT(ToString(<<"Next1", x, Next1>>))
====
