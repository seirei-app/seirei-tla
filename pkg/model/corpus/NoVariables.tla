---------------------------- MODULE NoVariables -----------------------------
(* Without a variable, a configuration needs no INIT. *)
EXTENDS Naturals

Yes == TRUE
Sum == 1 + 1 = 2
Later == <>Sum
Lazy == 1 = "a"

ASSUME Sum
=============================================================================
