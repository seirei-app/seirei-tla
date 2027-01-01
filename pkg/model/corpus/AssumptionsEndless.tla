------------------------- MODULE AssumptionsEndless -------------------------
(* Java runs out of stack, and TLC does not catch that as a failure of the assumption. *)
EXTENDS Naturals
endless[n \in Nat] == endless[n + 1]
ASSUME 1 = 1
ASSUME endless[0] = 1
ASSUME FALSE
=============================================================================
