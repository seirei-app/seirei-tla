Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/ChainedCdots.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

----------------------------- MODULE CdotChained -----------------------------
(* Three actions in a row.                                                  *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* the same without \cdot, worked out by hand.                              *)
EXTENDS Naturals

VARIABLE x

Init == x = 0
A(S) == \E n \in S : x' = x + n

Chained == x = 0 /\ A({1, 2}) \cdot A({3, 4}) \cdot A({5})
ChainedMeans == x = 0 /\ x' \in {9, 10, 11}
ChainedRight == x = 0 /\ A({1, 2}) \cdot (A({3, 4}) \cdot A({5}))
ChainedRightMeans == x = 0 /\ x' \in {9, 10, 11}

Next ==
  \/ Chained \/ ChainedMeans
  \/ ChainedRight \/ ChainedRightMeans
==============================================================================
