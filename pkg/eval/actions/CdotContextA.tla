Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/CdotWithContextA.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

---------------------------- MODULE CdotContextA -----------------------------
(* Both actions say what becomes of S.                                      *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* the same without \cdot, worked out by hand.                              *)
EXTENDS Naturals

VARIABLES x, S

Init == x = 0 /\ S = {1, 2}

A(n) == /\ x' = n
        /\ UNCHANGED S
B(n) == /\ x' = n + 1
        /\ UNCHANGED S

Composed == /\ x = 0
            /\ \E n \in S : n \in S /\ A(n) \cdot B(n)
ComposedMeans == x = 0 /\ x' \in {2, 3} /\ S' = {1, 2}

Next ==
  \/ Composed \/ ComposedMeans
==============================================================================
