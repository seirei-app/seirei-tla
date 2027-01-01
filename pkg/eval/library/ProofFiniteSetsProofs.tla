------------------------- MODULE ProofFiniteSetsProofs ------------------------
EXTENDS Integers, FiniteSets, FiniteSetTheorems_proofs

E1 == FiniteSubsetsOf({1, 2})
E2 == FiniteSubsetsOf({})
E3 == FiniteSubsetsOf(1..3) = SUBSET (1..3)
E4 == {1} \in FiniteSubsetsOf(Nat)
E5 == StrictSubsetOrdering({1, 2})
E6 == StrictSubsetOrdering({})
E7 == <<{1}, {1, 2}>> \in StrictSubsetOrdering({1, 2, 3})
E8 == FiniteSubsetsOf(5)
===============================================================================
