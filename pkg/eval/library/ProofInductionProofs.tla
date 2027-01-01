------------------------- MODULE ProofInductionProofs -------------------------
EXTENDS Integers, WellFoundedInduction_proofs

CONSTANT m

Less == {<<1, 2>>, <<2, 3>>, <<1, 3>>}
Steps == {<<1, 2>>, <<2, 3>>}
Count(g, x) == IF x = 1 THEN 1 ELSE x * g[x - 1]
Add(v, n) == v + n

E1 == IsTransitivelyClosedOn(Less, 1..3)
E2 == IsTransitivelyClosedOn(Steps, 1..3)
E3 == IsTransitivelyClosedOn({}, {})
\* A well founded relation has no infinite chain. TLC can tell that only where no function of the set exists.
E4 == IsWellFoundedOn(Less, {})
E5 == IsWellFoundedOn(Less, 1..3)
E6 == SetLessThan(3, Less, 1..3)
E7 == SetLessThan(1, Less, 1..3)
E8 == WFDefOn(Less, 1..3, Count)
E9 == WFInductiveDefines(<<1, 2, 6>>, 1..3, Count)
E10 == WFInductiveDefines(<<1, 2, 7>>, 1..3, Count)
E11 == OpDefinesFcn(<<1, 2, 6>>, 1..3, Count)
E12 == WFInductiveUnique(1..3, Count)
E13 == TransitiveClosureOn(Steps, 1..3)
E14 == TransitiveClosureOn({}, {1, 2})
E15 == OpToRel(<, 1..3)
E16 == OpToRel(LAMBDA x, y : x = y + 1, {1, 2})
E17 == PreImage(LAMBDA x : x % 2, 0..3, {<<0, 1>>})
E18 == LexPairOrdering(OpToRel(<, 1..2), OpToRel(<, 0..1), 1..2, 0..1)
E19 == LexProductOrdering(OpToRel(<, 0..1), 0..1, 2)
E20 == LexProductOrdering({}, {1}, 0)

E30 == NatInductiveDefHypothesis([n \in 0..3 |-> n], 0, Add)
\* Nothing that TLC can list is a function on Nat, and a model value is none.
E36 == NatInductiveDefConclusion(m, 0, Add)
E31 == NatInductiveDefConclusion([n \in 0..3 |-> n], 0, Add)
E32 == FiniteNatInductiveDefHypothesis([n \in 2..4 |-> n], 1, Add, 2, 4)
E33 == FiniteNatInductiveDefConclusion([n \in 2..4 |-> IF n = 2 THEN 1 ELSE IF n = 3 THEN 4 ELSE 8], 1, Add, 2, 4)
E34 == FiniteNatInductiveDefConclusion([n \in 2..4 |-> 1], 1, Add, 2, 4)
E35 == FiniteNatInductiveDefConclusion(<<>>, 1, Add, 2, 1)
===============================================================================
