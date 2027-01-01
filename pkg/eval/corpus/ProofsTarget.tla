------------------------ MODULE ProofsTarget ------------------------
(* Only the proofs of Proofs instantiate this module. *)
EXTENDS Integers
CONSTANT Width

(* The fields sort in the order of their first mention, which is here. *)
Fields(low, high) == TRUE
Written == [high |-> 1, low |-> 2]
Wide(n) == n + Width
=====================================================================
