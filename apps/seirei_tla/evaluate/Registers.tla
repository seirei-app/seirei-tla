---- MODULE Registers ----
(* TLC has no registers while it evaluates the constant definitions, so each TLCSet fails there without a word. *)
(* Used runs again for each assumption that names it, and only then its TLCSet counts. Unused never runs again. *)
EXTENDS TLC
Used == PrintT("used before") /\ TLCSet(1, 10) /\ PrintT("used after")
Unused == PrintT("unused before") /\ TLCSet(2, 20) /\ PrintT("unused after")
Stored == TLCGet(1)
Missing == TLCGet(2)
ASSUME PrintT(Used)
ASSUME PrintT(Used)
ASSUME PrintT(Stored)
ASSUME PrintT(Missing)
====
