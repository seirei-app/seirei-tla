------------------------------ MODULE SetKSubset ------------------------------
(* kSubset, which gives a set that is not listed until something needs it. *)
EXTENDS Integers, Sequences, FiniteSets, FiniteSetsExt, TLC

CONSTANTS m, n

Big == kSubset(2, 1..1000)
Medium == kSubset(2, 1..70)
Pair(x, y) == <<x, y>>

EValue1 == kSubset(2, {3, 1, 2})
EValue2 == kSubset(0, {3, 1, 2})
EValue3 == kSubset(3, {3, 1, 2})
EValue4 == kSubset(4, {3, 1, 2})
EValue5 == kSubset(-1, {3, 1, 2})
EValue6 == kSubset(1, {})
EValue7 == kSubset(0, {})
EValue8 == kSubset(2, {1, 1})
EValue9 == kSubset(1, SUBSET {1})
EValue10 == kSubset(2, {"b", "a", "c"})
EValue11 == kSubset(1, {m, 1, n})
EValue12 == kSubset(1, [{1} -> {2, 1}])
EValue13 == kSubset(2, {1, "a"})

EPrint1 == kSubset(1, 1..63)
EPrint2 == kSubset(1, 1..64)
EPrint3 == Big
EPrint4 == kSubset(20, 1..40)
EPrint5 == kSubset(0, Nat)
EPrint6 == kSubset(2, Nat)
EPrint7 == kSubset(-1, Nat)
EPrint8 == kSubset(2, {1, 2} \cup SUBSET {1})
EPrint9 == <<kSubset(2, 1..12), kSubset(1, 1..3)>>
EPrint10 == SUBSET kSubset(2, 1..1000)
EPrint11 == SUBSET kSubset(1, 1..2)
EPrint13 == ToString(kSubset(2, 1..3))
EPrint14 == ToString(kSubset(2, 1..1000))
EPrint15 == ToString(kSubset(2, Nat))
EPrint16 == {kSubset(1, 1..3)}
EPrint17 == ToString(kSubset(20, 1..40))
EPrint18 == PrintT(Big)
EPrint19 == PrintT(kSubset(2, {3, 2, 1}))

EOperand1 == kSubset("a", {1})
EOperand2 == kSubset(1, 42)
EOperand3 == kSubset(1, TRUE)
EOperand4 == kSubset(1, "foo")
EOperand5 == kSubset(1, <<1>>)
EOperand6 == kSubset(1, [a |-> 1])
EOperand7 == kSubset(1, [x \in {1} |-> x])
EOperand8 == kSubset(1, m)
EOperand9 == kSubset("a", 42)
EOperand10 == kSubset(1, [x \in SUBSET {1} |-> x])

ESize1 == Cardinality(Big)
ESize2 == Cardinality(kSubset(0, Nat))
ESize3 == Cardinality(kSubset(2, Nat))
ESize4 == Cardinality(kSubset(-3, Nat))
ESize5 == Cardinality(kSubset(20, 1..40))
ESize6 == Cardinality(kSubset(16, 1..33))
ESize7 == Cardinality(kSubset(17, 1..34))
ESize8 == Cardinality(kSubset(1000, 1..1000))
ESize9 == Cardinality(kSubset(1001, 1..1000))
ESize10 == Cardinality(kSubset(2, {1, 1, 2}))
ESize11 == Cardinality(kSubset(2, Nat \ {1}))
ESize12 == Cardinality(kSubset(31, 1..62))
ESize13 == Cardinality(kSubset(998, 1..1000))
ESize14 == Cardinality(kSubset(2, 1..65536))
ESize15 == Cardinality(kSubset(2, 1..65537))

EMember1 == {1, 2} \in Big
EMember2 == {1, 2, 3} \in Big
EMember3 == {1, 1001} \in Big
EMember4 == {5, 6} \in kSubset(2, Nat)
EMember5 == {5, -6} \in kSubset(2, Nat)
EMember6 == {} \in kSubset(0, Nat)
EMember7 == {1} \in kSubset(0, Nat)
EMember8 == 1 \in Big
EMember9 == 1 \in kSubset(-1, 1..3)
EMember10 == 1 \in kSubset(4, 1..3)
EMember11 == <<1, 2>> \in Big
EMember12 == <<1>> \in Big
EMember13 == {1, "a"} \in Big
EMember14 == {"a", "b"} \in Big
EMember15 == {2, 2, 1} \in Big
EMember16 == m \in Big
EMember17 == (SUBSET {1}) \in kSubset(2, SUBSET {1, 2})
EMember18 == [a |-> 1, b |-> 2] \in Big
EMember19 == (1..2) \in Big
EMember20 == "ab" \in Big
EMember21 == Nat \in Big
EMember22 == {1} \in kSubset(1, Nat \cup {"a"})

EFinite1 == IsFiniteSet(Big)
EFinite2 == IsFiniteSet(kSubset(2, Nat))
EFinite3 == IsFiniteSet(kSubset(0, Nat))
EFinite4 == IsFiniteSet(kSubset(-1, Nat))

EOrder1 == FoldSet(Pair, 0, kSubset(2, {4, 3, 1, 2}))
EOrder2 == CHOOSE s \in kSubset(2, {4, 3, 2}) : TRUE
EOrder3 == CHOOSE s \in Medium : s = {2, 3}
EOrder4 == {s \in kSubset(2, 1..4) : 1 \in s}
EOrder5 == {Cardinality(s) : s \in Medium}
EOrder6 == \A s \in Medium : Cardinality(s) = 2
EOrder7 == \E s \in kSubset(3, 1..200) : s = {1, 2, 5}
EOrder8 == [s \in kSubset(1, 1..2) |-> Cardinality(s)]
EOrder9 == \E s \in kSubset(2, Nat) : TRUE
EOrder10 == CHOOSE s \in kSubset(2, Nat) : TRUE
EOrder11 == {s \in kSubset(2, Nat) : TRUE}
EOrder12 == \E s \in kSubset(20, 1..40) : TRUE
EOrder13 == \E s \in kSubset(60, 1..120) : TRUE
EOrder14 == \E s \in kSubset(0, Nat) : s = {}
EOrder15 == \A s \in kSubset(5, 1..3) : FALSE
EOrder16 == CHOOSE s \in kSubset(5, 1..3) : TRUE
EOrder17 == FoldSet(Pair, 0, kSubset(2, {2, 3} \cup SUBSET {}))

EEqual1 == kSubset(0, 1..3) = kSubset(0, 1..4)
EEqual2 == kSubset(-1, 1..3) = kSubset(4, 1..3)
EEqual3 == kSubset(1, 1..3) = kSubset(2, 1..3)
EEqual4 == Big = kSubset(2, 1..1000)
EEqual5 == Big = kSubset(2, 1..1001)
EEqual6 == Big = SUBSET (1..1000)
EEqual7 == SUBSET (1..64) = kSubset(2, 1..64)
EEqual8 == kSubset(0, 1..3) = SUBSET {}
EEqual9 == SUBSET {} = kSubset(0, Nat)
EEqual10 == kSubset(1, 1..2) = {{1}, {2}}
EEqual11 == {{1}, {2}} = kSubset(1, 1..2)
EEqual12 == kSubset(-1, 1..2) = {}
EEqual13 == {} = kSubset(3, 1..2)
EEqual14 == kSubset(1, {1}) = SUBSET {1}
EEqual15 == kSubset(1, {"a"}) = kSubset(1, {1})
EEqual16 == kSubset(2, Nat) = kSubset(2, Nat)
EEqual17 == kSubset(2, Nat) = kSubset(2, Int)
EEqual18 == kSubset(1, 1..2) = 5
EEqual19 == kSubset(-1, 1..2) = SUBSET {}
EEqual20 == kSubset(2, Nat) = SUBSET Nat
EEqual21 == SUBSET {1} = kSubset(1, 1..2)
EEqual22 == kSubset(0, Nat) = kSubset(0, {})
EEqual23 == kSubset(0, Nat) = SUBSET {1}

ECompare1 == {kSubset(2, 1..8), kSubset(1, 1..5)}
ECompare2 == {kSubset(1, 1..3), kSubset(2, 1..3)}
ECompare3 == Cardinality({kSubset(0, Nat), kSubset(1, Nat)})
ECompare4 == Cardinality({SUBSET (1..64), kSubset(2, 1..64)})
ECompare5 == {kSubset(3, 1..6), kSubset(1, 1..20)}
ECompare6 == {SUBSET {1}, kSubset(1, {1, 2}), kSubset(0, {1}), kSubset(5, {1})}
ECompare7 == {kSubset(-1, {1}), kSubset(5, {1}), {}}
ECompare8 == {{{2}}, kSubset(1, {1})}
ECompare9 == {kSubset(1, {1, 2}), kSubset(1, {3, 4})}
ECompare10 == {kSubset(1, 1..2), 5}
ECompare11 == {SUBSET {}, kSubset(0, {1})}
ECompare12 == {kSubset(0, {1}), SUBSET {}}
ECompare13 == {kSubset(1, Nat), kSubset(1, Int)}
ECompare14 == {kSubset(1, Nat), kSubset(2, Int)}

EUndecided == 1 \in {x \in Nat : kSubset(1, x) = {}}
ESubset1 == kSubset(2, 1..3) \subseteq SUBSET (1..3)
ESubset2 == kSubset(0, 1..3) \subseteq SUBSET (1..2)
ESubset3 == kSubset(4, 1..3) \subseteq SUBSET (1..2)
ESubset4 == SUBSET (1..2) \subseteq kSubset(2, 1..3)
ESubset5 == Medium \subseteq kSubset(2, 1..71)
ESubset6 == Medium \subseteq SUBSET Nat
ESubset7 == kSubset(2, Nat) \subseteq SUBSET Nat
ESubset8 == kSubset(2, 1..3) \subseteq kSubset(1, 1..3)

EUnion1 == UNION Medium = 1..70
EUnion2 == UNION kSubset(2, {3, 1, 2})
EUnion3 == kSubset(1, 1..2) \cup {{3}}
EUnion4 == {{3}, {1}} \cap kSubset(1, 1..2)
EUnion5 == kSubset(1, 1..3) \ {{2}}
EUnion6 == kSubset(1, 1..3) \cap SUBSET {1}
EUnion7 == SUBSET kSubset(1, {1, 2})
EUnion8 == kSubset(1, {1, 2}) \X {1}
EUnion9 == [kSubset(1, {1, 2}) -> {1}]
EUnion10 == [{1} -> kSubset(1, {1, 2})]
EUnion11 == [{1} -> kSubset(3, {1, 2})]
EUnion12 == kSubset(3, {1, 2}) \X {1}
EUnion13 == kSubset(1, kSubset(1, {1, 2}))
EUnion14 == IsFiniteSet([Nat -> kSubset(-1, Nat)])
EUnion15 == kSubset(1, {1, 2})[1]
EUnion16 == [kSubset(1, {1, 2}) EXCEPT ![1] = 2]
EUnion17 == DOMAIN kSubset(1, {1, 2})
EUnion18 == kSubset(1, {1, 2}) /\ TRUE
EUnion19 == TLCEval(kSubset(1, {2, 1}))
EUnion20 == RandomElement(kSubset(2, {2, 1}))
EUnion21 == RandomElement(kSubset(2, 1..10))
EUnion22 == [Seq(kSubset(4, 1..3)) -> {1}] = {}
=============================================================================
