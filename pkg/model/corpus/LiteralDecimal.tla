---------------------------- MODULE LiteralDecimal ----------------------------
(* TLC reads every literal before it reads the configuration, also one that nothing uses. *)
EXTENDS Reals
Unused == 1.5
=============================================================================
