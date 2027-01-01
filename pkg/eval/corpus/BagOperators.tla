---- MODULE BagOperators ----
(* The operators of Bags, which TLC has in Java except for SubBag. *)
EXTENDS Integers, Sequences, Bags, TLC
Two == (1 :> 2) @@ (2 :> 1)
Named == [b |-> 2, a |-> 1]
Half(x) == x \div 2
Lazy == [s \in SUBSET {1} |-> 1]

EEmptyBag1 == EmptyBag
EEmptyBag2 == EmptyBag = <<>>
EEmptyBag3 == DOMAIN EmptyBag

EIsABag1 == IsABag(EmptyBag)
EIsABag2 == IsABag(<<1, 2>>)
EIsABag3 == IsABag(<<1, 0>>)
EIsABag4 == IsABag(<<"a">>)
EIsABag5 == IsABag(5)
EIsABag6 == IsABag({1})
EIsABag7 == IsABag(Named)
EIsABag8 == IsABag([x \in Nat |-> 1])
EIsABag9 == IsABag(Lazy)
EIsABag10 == IsABag([x \in {1, 2} |-> 1 \div (x - 1)])
EIsABag11 == IsABag([s \in SUBSET {1} |-> 1 \div 0])

EBagToSet1 == BagToSet(Two)
EBagToSet2 == BagToSet(Named)
EBagToSet3 == BagToSet(<<4, 5, 6>>)
EBagToSet4 == BagToSet(5)
EBagToSet5 == BagToSet({1})
EBagToSet6 == BagToSet(Lazy)
EBagToSet7 == BagToSet([s \in SUBSET {1} |-> 1 \div 0])
EBagToSet9 == BagToSet([b |-> 1, a |-> 2]) \cup {<<1>>}
EBagToSet8 == BagToSet(EmptyBag)

ESetToBag1 == SetToBag({3, 1, 3})
ESetToBag2 == SetToBag({})
ESetToBag3 == SetToBag(1..3)
ESetToBag4 == SetToBag(SUBSET {1})
ESetToBag5 == SetToBag({"b", "a"})
ESetToBag6 == SetToBag(1)
ESetToBag7 == SetToBag(Nat)
ESetToBag8 == SetToBag({1, "a"})
ESetToBag9 == SetToBag(<<1>>)
ESetToBag10 == SetToBag({x \in Nat : x < 2})

EBagIn1 == BagIn(1, Two)
EBagIn2 == BagIn(3, Two)
EBagIn3 == BagIn("a", Named)
EBagIn4 == BagIn("a", Two)
EBagIn5 == BagIn(1, 5)
EBagIn6 == BagIn(1, EmptyBag)
EBagIn7 == BagIn(1, {1})

ECopiesIn1 == CopiesIn(1, Two)
ECopiesIn2 == CopiesIn(3, Two)
ECopiesIn3 == CopiesIn(1, 5)
ECopiesIn4 == CopiesIn(1, <<"a">>)
ECopiesIn5 == CopiesIn(2, <<"a">>)
ECopiesIn6 == CopiesIn("a", Two)
ECopiesIn7 == CopiesIn(1, <<-4>>)

EBagCup1 == Two (+) Two
EBagCup2 == Two (+) SetToBag({3, 2})
EBagCup3 == EmptyBag (+) EmptyBag
EBagCup4 == Two (+) 5
EBagCup5 == 5 (+) Two
EBagCup6 == <<0>> (+) Two
EBagCup7 == Two (+) <<"a">>
EBagCup8 == <<2147483647>> (+) <<1>>
EBagCup9 == Two (+) Named
EBagCup10 == Named (+) [c |-> 1, a |-> 5]
EBagCup11 == Two \oplus Two
EBagCup12 == Lazy (+) Lazy
EBagCup13 == SetToBag({5, 3}) (+) SetToBag({4, 1})
EBagCup14 == SetToBag({{5}, {3}}) (+) SetToBag({{4}, {3}})

EBagDiff1 == Two (-) SetToBag({1})
EBagDiff2 == Two (-) Two
EBagDiff3 == SetToBag({1}) (-) Two
EBagDiff4 == Two (-) EmptyBag
EBagDiff5 == 5 (-) Two
EBagDiff6 == Two (-) 5
EBagDiff7 == <<"a">> (-) Two
EBagDiff8 == Two (-) <<"a">>
EBagDiff9 == <<1, 2>> (-) <<-3>>
EBagDiff10 == Two (-) Named
EBagDiff11 == Two \ominus Two
EBagDiff12 == EmptyBag (-) <<"a">>
EBagDiff13 == [c |-> 3, a |-> 2, b |-> 1] (-) [b |-> 1]

ESubsetEq1 == SetToBag({1}) \sqsubseteq Two
ESubsetEq2 == Two \sqsubseteq SetToBag({1, 2})
ESubsetEq3 == EmptyBag \sqsubseteq Two
ESubsetEq4 == 5 \sqsubseteq Two
ESubsetEq5 == Two \sqsubseteq 5
ESubsetEq6 == <<"a">> \sqsubseteq Two
ESubsetEq7 == Two \sqsubseteq <<"a">>
ESubsetEq8 == Two \sqsubseteq Named
ESubsetEq9 == SetToBag({9}) \sqsubseteq Two

EBagUnion1 == BagUnion({Two, SetToBag({2, 3})})
EBagUnion2 == BagUnion({Two, Two})
EBagUnion3 == BagUnion({})
EBagUnion4 == BagUnion({5})
EBagUnion5 == BagUnion({5, 6})
EBagUnion6 == BagUnion(5)
EBagUnion7 == BagUnion({<<1, 2>>, <<3>>, <<4, 5, 6>>})
EBagUnion8 == BagUnion({<<"a">>, <<"b">>})
EBagUnion9 == BagUnion({<<2147483647>>, <<1>>})
EBagUnion10 == BagUnion({SetToBag({x}) : x \in 1..4})
EBagUnion11 == BagUnion({<<1>>, 2})
EBagUnion12 == BagUnion({<<1>>, [a |-> 1]})
EBagUnion13 == BagUnion(Nat)
EBagUnion14 == BagUnion({EmptyBag, Two, <<1>>})

ESubBag1 == SubBag(SetToBag({1}))
ESubBag2 == SubBag(Two)
ESubBag3 == SubBag(EmptyBag)
ESubBag4 == SubBag(5)
ESubBag5 == SubBag([a |-> 1, b |-> 2])

EBagOfAll1 == BagOfAll(Half, SetToBag(1..5))
EBagOfAll2 == BagOfAll(LAMBDA x : x * 10, Two)
EBagOfAll3 == BagOfAll(Half, EmptyBag)
EBagOfAll4 == BagOfAll(Half, 5)
EBagOfAll5 == BagOfAll(Half, Named)
EBagOfAll6 == BagOfAll(Half, <<2147483647, 1, 2147483647>>)
EBagOfAll7 == BagOfAll(Half, <<"a", "b", "c">>)
EBagOfAll8 == BagOfAll(Half, <<"a">>)
EBagOfAll9 == BagOfAll(LAMBDA x : IF x = 1 THEN "a" ELSE 2, Two)
EBagOfAll10 == LET k == 3 IN BagOfAll(LAMBDA x : x + k, Two)
EBagOfAll11 == BagOfAll(LAMBDA x : {x, 3}, <<1, 2, 3>>)
EBagOfAll12 == BagOfAll(LAMBDA x : 1 \div 0, EmptyBag)

EBagCardinality1 == BagCardinality(Two)
EBagCardinality2 == BagCardinality(EmptyBag)
EBagCardinality3 == BagCardinality(<<1, 2, 3>>)
EBagCardinality4 == BagCardinality(5)
EBagCardinality5 == BagCardinality(<<"a">>)
EBagCardinality6 == BagCardinality(<<1, 0>>)
EBagCardinality7 == BagCardinality(<<2147483647, 1>>)
EBagCardinality8 == BagCardinality(Named)
EOrderCup == <<0>> (+) 2
EOrderCardinality == BagCardinality(<<2147483647, 1, "a">>)
EOrderCardinalityFirst == BagCardinality(<<"a", 2147483647, 1>>)
====
