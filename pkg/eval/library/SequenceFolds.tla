---------------------------- MODULE SequenceFolds ----------------------------
(* The operators of SequencesExt that apply an operator to the items. *)
EXTENDS Integers, Sequences, SequencesExt, FiniteSets, TLC

CONSTANT m

Minus(x, y) == x - y
Pair(x, y) == <<x, y>>
IsEven(n) == n % 2 = 0
Id1(x) == x
Four == <<1, 2, 3, 4>>
Seq3 == (3 :> "c") @@ (1 :> "a") @@ (2 :> "b")
Shown(x, y) == IF PrintT(<<x, y>>) THEN Append(y, x) ELSE y

EFoldSeq1 == FoldSeq(Minus, 10, <<1, 2, 3>>)
EFoldSeq2 == FoldSeq(Pair, "base", <<1, 2, 3>>)
EFoldSeq3 == FoldSeq(Pair, 0, <<>>)
EFoldSeq4 == FoldSeq(Pair, 0, Seq3)
EFoldSeq5 == FoldSeq(Pair, 0, [b |-> 1, a |-> 2])
EFoldSeq6 == FoldSeq(Pair, 0, [x \in {3, 1, 2} |-> x * x])
EFoldSeq7 == FoldSeq(Pair, 0, [x \in ({5} \cup SUBSET {1}) \ {5} |-> x])
EFoldSeq8 == FoldSeq(Pair, 0, "abc")
EFoldSeq9 == FoldSeq(Pair, 0, {1})
EFoldSeq10 == FoldSeq(+, 0, <<1, "a">>)
EFoldSeq11 == FoldSeq(Shown, <<>>, <<1, 2, 3>>)
EFoldSeq12 == FoldSeq(Pair, 0, [x \in Nat |-> x])
EFoldSeq13 == FoldSeq(Pair, 0, 1 \div 0)

EFoldLeft1 == FoldLeft(Pair, 0, Seq3)
EFoldLeft2 == FoldLeft(Pair, 0, [i \in 1..3 |-> i * i])
EFoldLeft3 == FoldLeft(Pair, 0, [i \in {2, 1} |-> i])
EFoldLeft4 == FoldLeft(Pair, 0, [a |-> 1])
EFoldLeft5 == FoldLeft(Pair, 0, "ab")
EFoldLeft6 == FoldLeft(Pair, 0, 2..3)
EFoldLeft7 == FoldLeft(Shown, 0, <<1, 2>>)
EFoldLeft8 == FoldLeft(Shown, 7, <<<<>>, <<>>>>)

EFoldRight1 == FoldRight(Minus, <<1, 2, 3>>, 10)
EFoldRight2 == FoldRight(Pair, <<1, 2, 3>>, "base")
EFoldRight3 == FoldRight(Pair, <<>>, 0)
EFoldRight4 == FoldRight(Pair, Seq3, 0)
EFoldRight5 == FoldRight(Pair, 5, 0)
EFoldRight6 == FoldRight(Pair, "ab", 0)
EFoldRight7 == FoldRight(Shown, <<1, 2, 3>>, <<>>)
EFoldRight8 == FoldRight(LAMBDA x, y : FoldRight(LAMBDA a, b : a - b, x, y), <<<<1, 2>>, <<3>>>>, 4)

EFoldLeftDomain1 == FoldLeftDomain(Pair, 0, <<"a", "b", "c">>)
EFoldLeftDomain2 == FoldLeftDomain(Pair, 0, <<>>)
EFoldLeftDomain3 == FoldLeftDomain(Pair, 0, Seq3)
EFoldLeftDomain4 == FoldLeftDomain(Pair, 0, {1})
EFoldLeftDomain5 == FoldLeftDomain(LAMBDA x, i : Append(x, Four[i]), <<>>, Four)

EFoldRightDomain1 == FoldRightDomain(Pair, <<"a", "b", "c">>, 0)
EFoldRightDomain2 == FoldRightDomain(Pair, <<>>, 0)
EFoldRightDomain3 == FoldRightDomain(Pair, Seq3, 0)
EFoldRightDomain4 == FoldRightDomain(Pair, [a |-> 1], 0)
EFoldRightDomain5 == FoldRightDomain(Shown, <<"a", "b">>, <<>>)

ESelectInSeq1 == SelectInSeq(Four, IsEven)
ESelectInSeq2 == SelectInSeq(<<1, 3>>, IsEven)
ESelectInSeq3 == SelectInSeq(<<>>, IsEven)
ESelectInSeq4 == SelectInSeq(5, IsEven)
ESelectInSeq5 == SelectInSeq(<<1>>, LAMBDA x : x)
ESelectInSeq6 == SelectInSeq(<<1>>, Id1)
ESelectInSeq7 == SelectInSeq(<<2, "a">>, IsEven)
ESelectInSeq8 == SelectInSeq(<<1, "a">>, IsEven)
ESelectInSeq9 == SelectInSeq(Seq3, LAMBDA x : x = "c")
ESelectInSeq10 == SelectInSeq("abc", LAMBDA x : x = "c")

ESelectInSubSeq1 == SelectInSubSeq(Four, 3, 4, IsEven)
ESelectInSubSeq2 == SelectInSubSeq(Four, 1, 1, IsEven)
ESelectInSubSeq3 == SelectInSubSeq(Four, 3, 2, IsEven)
ESelectInSubSeq4 == SelectInSubSeq(Four, 0, 2, IsEven)
ESelectInSubSeq5 == SelectInSubSeq(Four, 2, 5, IsEven)
ESelectInSubSeq6 == SelectInSubSeq(Four, 5, 6, IsEven)
ESelectInSubSeq7 == SelectInSubSeq(5, "a", 6, IsEven)
ESelectInSubSeq8 == SelectInSubSeq(Four, "a", "b", IsEven)
ESelectInSubSeq9 == SelectInSubSeq(Four, 1, "b", IsEven)
ESelectInSubSeq10 == SelectInSubSeq(Four, 1, 2, LAMBDA x : x)
ESelectInSubSeq11 == SelectInSubSeq(<<>>, 1, 0, IsEven)
ESelectInSubSeq12 == SelectInSubSeq(Four, -5, -6, IsEven)
ESelectInSubSeq13 == SelectInSubSeq(Four, -5, -4, IsEven)

ESelectLastInSeq1 == SelectLastInSeq(Four, IsEven)
ESelectLastInSeq2 == SelectLastInSeq(<<2, 3, 5>>, IsEven)
ESelectLastInSeq3 == SelectLastInSeq(<<1>>, IsEven)
ESelectLastInSeq4 == SelectLastInSeq(<<>>, IsEven)
ESelectLastInSeq5 == SelectLastInSeq([a |-> 1], IsEven)
ESelectLastInSeq6 == SelectLastInSeq(<<1>>, LAMBDA x : x)
ESelectLastInSeq7 == SelectLastInSeq(<<"a", 2>>, IsEven)

ESelectLastInSubSeq1 == SelectLastInSubSeq(Four, 1, 3, IsEven)
ESelectLastInSubSeq2 == SelectLastInSubSeq(Four, 3, 3, IsEven)
ESelectLastInSubSeq3 == SelectLastInSubSeq(Four, 3, 2, IsEven)
ESelectLastInSubSeq4 == SelectLastInSubSeq(Four, 0, 2, IsEven)
ESelectLastInSubSeq5 == SelectLastInSubSeq(Four, 2, 5, IsEven)
ESelectLastInSubSeq6 == SelectLastInSubSeq({5}, 1, 2, IsEven)
ESelectLastInSubSeq7 == SelectLastInSubSeq(Four, "a", 2, IsEven)
ESelectLastInSubSeq8 == SelectLastInSubSeq(Four, 1, {}, IsEven)
ESelectLastInSubSeq9 == SelectLastInSubSeq(Four, 1, 2, LAMBDA x : {x})

ERemoveFirstMatch1 == RemoveFirstMatch(Four, IsEven)
ERemoveFirstMatch2 == RemoveFirstMatch(<<1, 3>>, IsEven)
ERemoveFirstMatch3 == RemoveFirstMatch(<<>>, IsEven)
ERemoveFirstMatch4 == RemoveFirstMatch(<<2, "a">>, IsEven)
ERemoveFirstMatch5 == RemoveFirstMatch(<<1>>, LAMBDA x : x)
ERemoveFirstMatch6 == RemoveFirstMatch(3, IsEven)
ERemoveFirstMatch7 == RemoveFirstMatch(Seq3, LAMBDA x : x = "b")

(* An error inside of an operator that is applied, and its class. *)
EError1 == m \in {x \in {1, 2, m} : FoldLeft(Minus, 0, 5) = 0}
EError2 == 1 \in {x \in Nat : FoldLeft(Minus, 0, x) = 0}
EError3 == 1 \in {x \in Nat : FoldLeft(LAMBDA a, b : a \div b, 1, <<0>>) = 0}
EError4 == 1 \in {x \in Nat : FoldLeft(LAMBDA a, b : a = b, "a", <<0>>)}
EError5 == FoldLeft(LAMBDA a, b : a = b, "a", <<0>>)
EError6 == FoldLeft(LAMBDA a, b : Head(b), "a", <<<<>>>>)
EError7 == FoldLeft(LAMBDA a, b : b[2], "a", <<<<>>>>)

(* A fold over many items does not nest. *)
EMany1 == FoldLeft(+, 0, [i \in 1..20000 |-> i % 7])
EMany2 == FoldRight(+, [i \in 1..20000 |-> i % 7], 0)
=============================================================================
