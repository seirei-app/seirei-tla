------------------------------ MODULE Framework ------------------------------
EXTENDS Integers, Sequences, SequencesExt, Bitwise, IOUtils, TLCExt, FiniteSetTheorems, Apalache

E1 == FoldLeft(LAMBDA x, y : x - y, 10, <<1, 2, 3>>)
E2 == FoldLeft(LAMBDA x, y : x - y, 10, <<>>)
E3 == FoldLeft(+, 0, [i \in 1..3 |-> i])
E4 == FoldLeft(LAMBDA x, y : x \o y, "", <<"a", "b">>)
E5 == FoldLeft(LAMBDA x, y : x + y, 0, 5)
E6 == FoldLeft(LAMBDA x, y : x + y, 0, <<1, "a">>)
E7 == FoldLeft(LAMBDA x, y : FoldLeft(LAMBDA a, b : a * b, x, y), 1, <<<<2, 3>>, <<4>>>>)
E9 == Contains(<<1, 2>>, 2)
E10 == Contains(<<1, 2>>, 3)
E11 == Contains(1, 2)
E12 == Contains(<<1>>, "a")
E13 == 6 & 3
E14 == atoi("-12")
E15 == atoi("x")
E16 == atoi(3)
E17 == TLCNoOp({2, 1})
E18 == TLCDefer(1 \div 0)
=============================================================================
