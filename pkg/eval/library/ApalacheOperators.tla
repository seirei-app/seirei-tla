--------------------------- MODULE ApalacheOperators --------------------------
EXTENDS Integers, Sequences, FiniteSets, TLC, Apalache

Plus(x, y) == x + y

E1 == 1 := 1
E2 == 1 := 2
E3 == <<1>> := [i \in 1..1 |-> i]
E4 == 1 := "a"
E10 == Gen(3)
E11 == Guess({2, 1, 3})
E12 == Guess({})
E13 == Guess(5..7)
E20 == SetAsFun({<<1, "a">>, <<2, "b">>})
E21 == SetAsFun({})
E22 == SetAsFun({<<1, 5>>, <<1, 4>>, <<2, 4>>})
E23 == SetAsFun({1})
E30 == MkSeq(3, LAMBDA i : i * i)
E31 == MkSeq(0, LAMBDA i : i)
E32 == MkSeq(-1, LAMBDA i : i)
E33 == Len(MkSeq(3, -.))
E40 == FunAsSeq([i \in 1..4 |-> 2 * i], 3, 4)
E41 == FunAsSeq([i \in 1..4 |-> 2 * i], 0, 4)
E42 == FunAsSeq([i \in 1..2 |-> i], 2, 3)
E43 == FunAsSeq((2 :> 5 @@ 1 :> 4), 2, 2)
E44 == FunAsSeq(<<1>>, 3, 1)
E50 == Skolem(\E x \in 1..3 : x = 2)
E51 == Expand(SUBSET {1, 2})
E52 == ConstCardinality(Cardinality({1, 2}) >= 2)
E60 == ApaFoldSet(Plus, 0, 1..4)
E61 == ApaFoldSet(LAMBDA x, y : Append(x, y), <<>>, {3, 1, 2})
E62 == ApaFoldSet(Plus, 7, {})
E63 == ApaFoldSet(Plus, 7, 1)
E70 == ApaFoldSeqLeft(Plus, 0, <<1, 2, 3>>)
E71 == ApaFoldSeqLeft(LAMBDA x, y : <<x, y>>, 0, <<1, 2>>)
E72 == ApaFoldSeqLeft(Plus, 0, <<>>)
E73 == ApaFoldSeqLeft(Plus, 0, 5)
E80 == Repeat(LAMBDA x, i : x * 2 + i, 3, 1)
E81 == Repeat(Plus, 0, 5)
E82 == Repeat(Plus, -2, 5)
===============================================================================
