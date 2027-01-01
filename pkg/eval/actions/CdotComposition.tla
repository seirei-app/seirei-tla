Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/ActionComposition.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

--------------------------- MODULE CdotComposition ---------------------------
(* A \cdot B takes a step of A and then a step of B. The same state can     *)
(* come from several states between them.                                   *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* the same without \cdot, worked out by hand.                              *)
EXTENDS Naturals

VARIABLE x

Init == x = 0

A == \/ /\ x \in {0}
        /\ x' \in {1, 2, 3}
     \/ /\ x \in {4}
        /\ x' \in {5}

B == \/ /\ x \in {1, 2}
        /\ x' \in {2, 4}
     \/ /\ x \in {5}
        /\ x' \in {6}

Composed == A \cdot B
ComposedMeans == (x = 0 /\ x' \in {2, 4}) \/ (x = 4 /\ x' = 6)
Reverse == B \cdot A
ReverseMeans == x \in {1, 2} /\ x' = 5
Guarded == (x < 3 \/ ENABLED (A \cdot B)) /\ x' = x
GuardedMeans == x \in {0, 1, 2, 4} /\ x' = x

Next ==
  \/ Composed \/ ComposedMeans
  \/ Reverse \/ ReverseMeans
  \/ Guarded \/ GuardedMeans
==============================================================================
