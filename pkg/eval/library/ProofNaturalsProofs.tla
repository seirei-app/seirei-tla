-------------------------- MODULE ProofNaturalsProofs -------------------------
EXTENDS Integers, NaturalsInduction_proofs
CONSTANT m

Add(v, n) == v + n

E36 == NatInductiveDefConclusion(m, 0, Add)
E31 == NatInductiveDefConclusion([n \in 0..3 |-> n], 0, Add)
E32 == FiniteNatInductiveDefHypothesis([n \in 2..4 |-> n], 1, Add, 2, 4)
E33 == FiniteNatInductiveDefConclusion([n \in 2..4 |-> IF n = 2 THEN 1 ELSE IF n = 3 THEN 4 ELSE 8], 1, Add, 2, 4)
E34 == FiniteNatInductiveDefConclusion([n \in 2..4 |-> 1], 1, Add, 2, 4)
E35 == FiniteNatInductiveDefConclusion(<<>>, 1, Add, 2, 1)
===============================================================================
