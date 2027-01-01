---- MODULE FactsEvaluatedDefinition ----
\* `TLCEval` of a definition that only seems constant, alone and under a prime.
EXTENDS Integers, TLC
VARIABLE x

L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1 /\ PrintT(<<"next", L, L', TLCEval(L), TLCEval(L'), TLCEval(L)'>>)
====
