---------------------------- MODULE LiteralLarge ----------------------------
(* TLC reads every literal before it reads the configuration, also one that nothing uses. *)
EXTENDS Naturals
Unused == 2147483648
=============================================================================
