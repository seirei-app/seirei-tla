---- MODULE InstanceMemory ----
(* What TLC remembers of a definition that an INSTANCE made. TLCEval keeps no value where an INSTANCE replaces *)
(* something, however far away. Instances that replace nothing share one value.                              *)
EXTENDS Integers, TLC
INSTANCE InstanceMemoryOpen WITH C <- 2
K == INSTANCE InstanceMemoryNamed
U == INSTANCE InstanceMemoryUnnamed
O == INSTANCE InstanceMemoryOpen WITH C <- 4
I == INSTANCE InstanceMemoryClosed
J == INSTANCE InstanceMemoryClosed
EHere == <<TLCSet(50, 1), Kept, TLCSet(50, 2), Kept>>
EHereAdded == <<TLCSet(50, 1), Added, TLCSet(50, 2), Added>>
ENested == <<TLCSet(50, 1), K!M!Kept, TLCSet(50, 2), K!M!Kept>>
ENestedAdded == <<TLCSet(50, 1), K!M!Added, TLCSet(50, 2), K!M!Added>>
EUnnamed == <<TLCSet(50, 1), U!Kept, TLCSet(50, 2), U!Kept>>
EShared == <<TLCSet(50, 1), I!Kept, TLCSet(50, 2), J!Kept>>
EResetHere == TLCSet(51, 5) /\ Reset /\ TLCGet(51) = 5
EResetNamed == TLCSet(51, 5) /\ O!Reset /\ TLCGet(51) = 5
EResetNested == TLCSet(51, 5) /\ K!M!Reset /\ TLCGet(51) = 5
EPickedHere == Picked = Picked
EPickedNamed == O!Picked = O!Picked
EPickedNested == K!M!Picked = K!M!Picked
EPickedUnnamed == U!Picked = U!Picked
====
