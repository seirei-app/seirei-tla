------------------------- MODULE SetOperators -------------------------
(* \cup, \cap, \, UNION, SUBSET, filters and maps, also where a part of *)
(* the result has no end.                                               *)
EXTENDS Integers

Boom == 1 \div 0

ECupExplicit == {3, 1} \cup {2, 1}
ECupRanges == 1..2 \cup 2..4
ECupPowers == (SUBSET {1}) \cup (SUBSET {2})
ECupPowerExplicit == (SUBSET {1}) \cup {{5}}
ECupExplicitPower == {{5}} \cup (SUBSET {1})
ECupNatEmpty == Nat \cup {}
ECupEmptyNat == {} \cup Nat
ECupExplicitNat == {1} \cup Nat
ECupNatInt == Nat \cup Int
ECupProduct == ({1} \X {2}) \cup ({3} \X {4})
ECupNumber == {1} \cup 2
ECupNumberLeft == 2 \cup {1}
ECupMixedKinds == {1} \cup {"a"}
ECupSpelling == {1} \union {2}
ECupThree == {1} \cup {2} \cup {3}

ECapExplicit == {3, 1, 2} \cap {2, 3, 4}
ECapRanges == 1..5 \cap 3..9
ECapDisjoint == {1} \cap {2}
ECapNat == {-1, 0, 1} \cap Nat
ECapNatLeft == Nat \cap {-1, 0, 1}
ECapNatInt == Nat \cap Int
ECapPowers == (SUBSET {1, 2}) \cap (SUBSET {2, 3})
ECapString == {"a"} \cap STRING
ECapStringNumber == {1} \cap STRING
ECapNumber == {1} \cap 1
ECapNumberLeft == 1 \cap {1}
ECapEmptyNumber == {} \cap 1
ECapSpelling == {1, 2} \intersect {2}

EDiffExplicit == {3, 1, 2} \ {2}
EDiffRange == 1..5 \ 2..3
EDiffNat == {-1, 0, 1} \ Nat
EDiffFromNat == Nat \ {0}
EDiffFromNatMember == 0 \in Nat \ {0}
EDiffPower == (SUBSET {1, 2}) \ {{}}
EDiffNumber == {1} \ 1
EDiffNumberLeft == 1 \ {1}
EDiffEmptyNumber == {} \ 1
EDiffSelf == {1, 2} \ {2, 1}
EDiffMixed == {1} \ {"a"}

EUnionExplicit == UNION {{1, 2}, {3}, {}}
EUnionEmpty == UNION {}
EUnionRanges == UNION {1..2, 4..5}
EUnionPower == UNION SUBSET {1, 2, 3}
EUnionNested == UNION {UNION {{1}, {2}}, {3}}
EUnionNumber == UNION {1, 2}
EUnionWithNat == UNION {Nat}
EUnionMap == UNION {{x, x * 10} : x \in 1..3}
EUnionOfFunctionSets == UNION {[{1} -> {2}], [{1} -> {3}]}
EUnionEmptyMember == 1 \in UNION {}
EUnionLazyParts == UNION {SUBSET {1}, SUBSET {2}}

EPowerOfNumber == SUBSET 1
EPowerOfNumberMember == {} \in SUBSET 1
EPowerOfPower == SUBSET SUBSET {1}
EPowerEqual == SUBSET {1, 2} = SUBSET {2, 1}
EPowerOfRange == SUBSET (1..2)

EFilterExplicit == {x \in {5, 3, 4} : x > 3}
EFilterRange == {x \in 1..10 : x % 3 = 0}
EFilterNone == {x \in 1..3 : FALSE}
EFilterEmpty == {x \in {} : Boom = 1}
EFilterNumber == {x \in 1..3 : x}
EFilterFails == {x \in 0..3 : 6 \div x = 2}
EFilterPower == {s \in SUBSET {1, 2, 3} : 2 \in s}
EFilterFunctions == {f \in [{1, 2} -> {1, 2}] : f[1] = f[2]}
EFilterRecords == {r \in [a : 1..2, b : 1..2] : r.a < r.b}
EFilterOfNumber == {x \in 1 : TRUE}
EFilterOfTuple == {x \in <<1>> : TRUE}
EFilterLazyNumber == {s \in SUBSET {1} : 1}
EFilterOfFilter == {x \in {y \in 1..6 : y > 2} : x < 5}
EFilterTuple == {<<a, b>> \in {<<1, 2>>, <<2, 1>>} : a < b}
EFilterTupleOtherLength == {<<a, b>> \in {<<1, 2>>, <<1, 2, 3>>} : TRUE}
EFilterTupleNotTuple == {<<a, b>> \in {1, 2} : TRUE}
EFilterTupleFunction == {<<a, b>> \in {[i \in 1..2 |-> 3 - i]} : a > b}
EFilterTupleLazy == {<<a, b>> \in {1, 2} \X {1, 2} : a = b}
EFilterTupleLazyLength == {<<a, b>> \in {1} \X {1} \X {1} : TRUE}
EFilterTupleNumber == {<<a, b>> \in {<<1, 2>>} : a}
EFilterTupleNat == <<1, 2>> \in {<<a, b>> \in Nat \X Nat : a < b}
EFilterTupleNatLength == <<1, 2, 3>> \in {<<a, b>> \in Nat \X Nat : a < b}
EFilterTuplePowerLength == <<1>> \in {<<a, b>> \in [{1} -> Nat] : TRUE}
EFilterKeepsDuplicates == {x \in {1, 1, 2} : TRUE}

EMap == {x * x : x \in -2..2}
EMapTwo == {<<x, y>> : x \in 1..2, y \in 3..4}
EMapShared == {x + y : x, y \in 1..2}
EMapTuple == {a + b : <<a, b>> \in {<<1, 2>>, <<3, 4>>}}
EMapTupleFunction == {a + b : <<a, b>> \in {[i \in 1..2 |-> i]}}
EMapTupleProduct == {a * b : <<a, b>> \in {2, 3} \X {5}}
EMapTupleLength == {a : <<a, b>> \in {<<1>>}}
EMapEmpty == {Boom : x \in {}}
EMapFails == {1 \div x : x \in 0..1}
EMapNat == {x : x \in Nat}
EMapNumber == {x : x \in 1}
EMapMixed == {IF x = 1 THEN 1 ELSE "a" : x \in 1..2}
EMapNested == {{y : y \in 1..x} : x \in 1..3}
EMapConstant == {7 : x \in 1..3}
EMapSecondEmpty == {x : x \in 1..2, y \in {}}
EMapRecords == {[k |-> x] : x \in {2, 1}}

EEnumerateFails == {1, Boom}
EEnumerateSets == {{2, 1}, {1}, {}, {1, 2}}
EEnumerateMixed == {1, TRUE}
EEnumerateMixedLater == {1, 2, "a"}
EEnumerateMixedOne == {"a", {1}}
EEnumerateSetTuple == {{1}, <<1>>}
EEnumerateFunctions == {<<1, 2>>, [i \in 1..2 |-> i], [i \in {2, 1} |-> i]}
EEnumerateRecordFunction == {[a |-> 1], [x \in {"a"} |-> 1]}
EEnumerateNat == {Nat, Nat}
EEnumerateNatExplicit == {Nat, {1}}
EEnumerateOneLazy == {SUBSET {1}}
=======================================================================
