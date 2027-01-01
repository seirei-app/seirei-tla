Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/ActionCompositionDistributive.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

------------------------- MODULE CdotDiffersInstance -------------------------
(* A \cdot B inside an INSTANCE with x <- z and y <- z. Between A and B the *)
(* instantiated module has an x and a y of its own. Specifying Systems,     *)
(* section 17.8, gives them new names before it substitutes: ($x = z /\ $y  *)
(* = z + 1) \cdot ($x # $y /\ z' = $x /\ z' = $x).                          *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* without \cdot what the first one means in TLA+. The comment says why TLC *)
(* generates something else. The recorded states show both.                 *)
EXTENDS Naturals

VARIABLES x, y, z

HL == INSTANCE CdotHighLow WITH x <- z, y <- z

Init == x = 0 /\ y = 0 /\ z = 1

(* TLC has one z for $x and $y, so z = z and z = z + 1, which is false. *)
Composed == UNCHANGED <<x, y>> /\ HL!Next
ComposedMeans == UNCHANGED <<x, y, z>>

Next ==
  \/ Composed \/ ComposedMeans
==============================================================================
