Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test-model/cdot/CdotWithContextD.tla
Revision 76957193632dfd942458f266b907ed32d591e4fd, changed.
MIT license, see THIRD-PARTY-NOTICES.md

------------------------- MODULE CdotDiffersContext --------------------------
(* The first action gives S a next value of its own.                        *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* without \cdot what the first one means in TLA+. The comment says why TLC *)
(* generates something else. The recorded states show both.                 *)
EXTENDS Naturals

VARIABLES x, S

Init == x = 0 /\ S = {1, 2}

A(n) == x' = n
B(n) == x' = n + 1

(* TLC starts the state between the actions with the old value of S, because *)
(* S' has a value already. S' = {} is then false, so TLC has no next state.  *)
(* In TLA+ S' = {} is about the state between the actions, which UNCHANGED S *)
(* says nothing about.                                                       *)
Composed == /\ x = 0
            /\ UNCHANGED S
            /\ \E n \in S : n \in S /\ (A(n) /\ S' = {}) \cdot B(n)
ComposedMeans == x = 0 /\ x' \in {2, 3} /\ UNCHANGED S

(* The example of the issue. In TLA+ the next state is x = 2 with the old S. *)
Smallest == UNCHANGED S /\ ((x' = 1 /\ S' = {}) \cdot (x' = 2))
SmallestMeans == x' = 2 /\ UNCHANGED S

Next ==
  \/ Composed \/ ComposedMeans
  \/ Smallest \/ SmallestMeans
==============================================================================
