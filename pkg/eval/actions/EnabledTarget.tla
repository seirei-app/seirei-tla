---------------------------- MODULE EnabledTarget ----------------------------
(* The module whose ENABLED the instances of EnabledInstances use.          *)
EXTENDS Integers

CONSTANT K
VARIABLES u, v

Differ == u' = 1 /\ v' = 2
Reached == u' = K /\ v' = u
Kept == UNCHANGED <<u, v>> /\ u' = 0
Searched == u' \in 0..1 /\ v' \in 0..1 /\ u' # v'
CanDiffer == ENABLED Differ
CanReach == ENABLED Reached
CanKeep == ENABLED Kept
CanSearch == ENABLED Searched
CanCompare == ENABLED (u' = v /\ v' = u /\ u' # v')
CanStep == ENABLED <<u' = K>>_u
CanBox == ENABLED ([u' = K]_u /\ u' = 1)
CanGuard(n) == ENABLED (u = n /\ u' = n + 1)
CanExist == \E n \in 0..1 : ENABLED (u = n /\ v' = n)
Move == CanDiffer /\ u' = K
==============================================================================
