---- MODULE ExtCacheEndless ----
(* The key of a TLCCache is a set without end, which has no hash. *)
EXTENDS Integers, TLCExt
VARIABLE x
Init == x = 1
Next == UNCHANGED x
Kept == TLCCache(x, Nat) > 0
====
