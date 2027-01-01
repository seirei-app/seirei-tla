---- MODULE RootComposedExpanded ----
EXTENDS Naturals, TLC
VARIABLES x, su, sv
Composed ==
  ENABLED ((su' = x + 1 /\ sv' = x) \cdot (su' = su + 1 /\ sv' = su /\ su' # sv'))
Init == x \in 0..2 /\ su = 0 /\ sv = 0
Next == UNCHANGED <<x, su, sv>>
Inv == PrintT(ToString(<<"Composed", x, Composed>>))
====
