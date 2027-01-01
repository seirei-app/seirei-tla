Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/ActionCompositionDistributive.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

----------------------------- MODULE CdotHighLow -----------------------------
(* The module HL that CdotDistributive and CdotDiffersInstance instantiate. *)
EXTENDS Naturals

VARIABLES x, y

A == /\ y' = x + 1
     /\ x' = x
B == /\ x # y
     /\ y' = x
     /\ x' = x
Next == A \cdot B
==============================================================================
