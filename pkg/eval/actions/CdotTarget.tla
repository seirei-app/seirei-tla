----------------------------- MODULE CdotTarget ------------------------------
(* The module that CdotActions, CdotEnabled and CdotDiffersEnabled          *)
(* instantiate.                                                             *)
EXTENDS Integers

VARIABLES u, v

Up == u' = u + 1 /\ UNCHANGED v
Swap == u' = v /\ v' = u
Composed == Up \cdot Swap
CanCompose == ENABLED (Up \cdot (u = 1 /\ Swap))
Apart == (u' = 1 /\ v' = 2) \cdot (u # v /\ u' = 0 /\ v' = 0)
CanPart == ENABLED Apart
==============================================================================
