---- MODULE RootMovedExpanded ----
\* RootMoved without INSTANCE. The shadows su and sv are the u and v of the states that Moved binds.
EXTENDS Naturals, TLC
VARIABLES x, su, sv
Recursive == <<
  ENABLED (su' = 1 /\ sv' = 2),
  ENABLED (su' = 1 /\ sv' = 1 /\ sv' = 2),
  ENABLED ((su' = 1 /\ sv' = 2 /\ x' = x) \cdot (su = 1 /\ sv = 2 /\ su' = sv /\ sv' = sv /\ x' = x)),
  ENABLED ((su' = 1 /\ sv' = 2 /\ x' = x) \cdot (su = sv /\ su' = sv /\ sv' = sv /\ x' = x))>>
Outside == <<
  ENABLED (su' = 1 /\ sv' = 2),
  ENABLED (su' = 1 /\ su' = 2),
  ENABLED ((su' = 1 /\ sv' = 2 /\ x' = x) \cdot (su = 1 /\ sv = 2 /\ su' = sv /\ sv' = sv /\ x' = x)),
  ENABLED ((su' = 2 /\ sv' = 2 /\ x' = x) \cdot (su = 1 /\ sv = 2 /\ su' = sv /\ sv' = sv /\ x' = x)),
  ENABLED ((su' = 1 /\ sv' = 2 /\ x' = x) \cdot (su = 1 /\ su' = sv /\ sv' = sv /\ x' = x)),
  ENABLED ((su' = 1 /\ sv' = 2 /\ x' = x) \cdot (su = 2 /\ su' = sv /\ sv' = sv /\ x' = x)),
  ENABLED (su' = 1 /\ sv' = 2)>>
Path == <<
  ENABLED (su' = 1 /\ sv' = 2),
  ENABLED (su' = 1 /\ su' = 2),
  ENABLED ((su' = 1 /\ sv' = 2 /\ x' = x) \cdot (su # sv /\ su' = sv /\ sv' = sv /\ x' = x)),
  ENABLED ((su' = 1 /\ sv' = 2 /\ x' = x) \cdot (su = sv /\ su' = sv /\ sv' = sv /\ x' = x)),
  \* The root's own ENABLED binds only x.
  ENABLED (x' = 1 /\ x' = 2)>>
Init == x \in 0..2 /\ su = 0 /\ sv = 0
Next == UNCHANGED <<x, su, sv>>
Inv == PrintT(ToString(<<"Moved", x, Recursive, Outside, Path>>))
====
