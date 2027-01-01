Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/ActionCompositionDistributive.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

-------------------------- MODULE CdotDistributive ---------------------------
(* With x <- z and y <- z, HL!A says z' = z + 1 and z' = z. So it has no    *)
(* next state, and neither has a composition of it. CdotDiffersInstance has *)
(* the other half of this model.                                            *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* the same without \cdot, worked out by hand.                              *)
EXTENDS Naturals

VARIABLES x, y, z

HL == INSTANCE CdotHighLow WITH x <- z, y <- z

Init == x = 0 /\ y = 0 /\ z = 1

Composed == (HL!A \cdot HL!B) /\ x' = x /\ y' = y
ComposedMeans == FALSE /\ UNCHANGED <<x, y, z>>

Next ==
  \/ Composed \/ ComposedMeans
==============================================================================
