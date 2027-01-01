---- MODULE RootReachExpanded ----
\* RootReach without INSTANCE. The shadow su stands for the primed u, and x is only the x of Shared.
EXTENDS Naturals, TLC
VARIABLES x, su
Reach == <<
  <<ENABLED (x' = 1 /\ x' = 2 /\ su' = 1),
    ENABLED (x' = 1 /\ su' = 2),
    ENABLED (su' = 1 /\ x' = 2 /\ su' = 3),
    ENABLED (su' = 1 /\ x' = 2 /\ su' = 3),
    ENABLED (su' = 1 /\ x' = 2 /\ su' = 3)>>,
  <<ENABLED (x' = 1 /\ su' = 2),
    ENABLED (x' = 1 /\ su' = 2),
    ENABLED (x' = 1 /\ su' = 2 /\ x' = 2)>>,
  <<ENABLED (x' = 2 /\ su' = 1),
    ENABLED (x' = 2 /\ su' = 1),
    ENABLED (x' = 1 /\ x' = 2 /\ su' = 1)>>>>
Init == x \in 0..2 /\ su = 0
Next == UNCHANGED <<x, su>>
Inv == PrintT(ToString(<<"Reach", x, Reach>>))
====
