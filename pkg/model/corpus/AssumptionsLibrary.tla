------------------------- MODULE AssumptionsLibrary -------------------------
(* The assumptions that need more than Naturals and Integers. *)
EXTENDS FiniteSets, Sequences, TLC
ASSUME Cardinality({1, 2, 2}) = 2
ASSUME Len(<<1, 2>>) = 2 /\ Head(<<3>>) = 3
ASSUME Assert(TRUE, "not printed")
ASSUME Assert(FALSE, "printed")
=============================================================================
