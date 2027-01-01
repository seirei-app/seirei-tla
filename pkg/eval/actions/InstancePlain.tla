---------------------------- MODULE InstancePlain ----------------------------
(* A module without constants and variables. An INSTANCE of it substitutes  *)
(* nothing, so TLC sees through it when it splits Next.                     *)
EXTENDS Integers

To(a, n) == a' = n
Either(a, b) == (a' = 0 /\ b' = 1) \/ (a' = 1 /\ b' = 0)
Numbers == {0, 1}
==============================================================================
