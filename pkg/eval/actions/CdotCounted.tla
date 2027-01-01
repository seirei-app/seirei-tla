Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/ChainedCdots.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

----------------------------- MODULE CdotCounted -----------------------------
(* A register counts the states between three actions in a row, as in the    *)
(* original. It also shows how far TLC goes in ENABLED and in a given step.  *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* the same without \cdot, worked out by hand.                              *)
EXTENDS Naturals, TLC

VARIABLE x

Init == TLCSet(0, 0) /\ x = 0
A(S) == \E n \in S : x' = x + n /\ TLCSet(0, TLCGet(0) + x')
Reset == x = 0 /\ TLCSet(0, 0)

Chained == x = 0 /\ A({1, 2}) \cdot A({3, 4}) \cdot A({5})
ChainedMeans == x = 0 /\ x' \in {9, 10, 11}
Total == x = 0 /\ x' = TLCGet(0)
TotalMeans == x = 0 /\ x' = 63
ChainedRight == Reset /\ A({1, 2}) \cdot (A({3, 4}) \cdot A({5}))
ChainedRightMeans == x = 0 /\ x' \in {9, 10, 11}
Right == x = 0 /\ x' = TLCGet(0)
RightMeans == x = 0 /\ x' = 63
Asked == Reset /\ (ENABLED (A({1, 2}) \cdot A({3, 4}))) /\ x' = TLCGet(0)
AskedMeans == x = 0 /\ x' = 7
Given == Reset /\ x' = 5 /\ (A({1, 2}) \cdot A({3, 4}))
GivenMeans == x = 0 /\ x' = 5
Steps == x = 0 /\ x' = TLCGet(0)
StepsMeans == x = 0 /\ x' = 8

Next ==
  \/ Chained \/ ChainedMeans
  \/ Total \/ TotalMeans
  \/ ChainedRight \/ ChainedRightMeans
  \/ Right \/ RightMeans
  \/ Asked \/ AskedMeans
  \/ Given \/ GivenMeans
  \/ Steps \/ StepsMeans
==============================================================================
