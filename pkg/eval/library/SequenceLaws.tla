---- MODULE SequenceLaws ----
(* The definitions of SequencesExtTheorems. Only a model value compares with a function on Seq(S). *)
EXTENDS SequencesExtTheorems
CONSTANT m

Def(x, s) == <<x, s>>

ETail1 == TailInductiveDefConclusion(m, {1}, 0, Def)
ETail2 == TailInductiveDefConclusion(<<>>, {1}, 0, Def)
ETail3 == TailInductiveDefConclusion([a |-> 1], {1}, 0, Def)
ETail4 == TailInductiveDefHypothesis(m, {1}, 0, Def)
EFront1 == FrontInductiveDefConclusion(m, {1}, 0, Def)
EFront2 == FrontInductiveDefConclusion(1, {1}, 0, Def)
EFront3 == FrontInductiveDefHypothesis(m, {1}, 0, Def)
EStrict1 == StrictPrefixesDetermineDef({1}, Def)
EStrict2 == StrictSuffixesDetermineDef({1}, Def)
====
