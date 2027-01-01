------------------------- MODULE Enumerations -------------------------
(* Sets that cannot be enumerated or counted, and sets that are too     *)
(* large to count.                                                      *)
EXTENDS Integers

CONSTANTS model, t_one, u_one

Each(S) == \E x \in S : TRUE
Size(S) == S = {}

EEachUnion == Each(UNION {1..2, Nat})
EEachPower == Each(SUBSET Nat)
EEachPowerOfNumber == Each(SUBSET 5)
EEachFunctionsFromNat == Each([Nat -> {1}])
EEachFunctionsToNat == Each([{1} -> Nat])
EEachFunctionsFromNumber == Each([1 -> {1}])
EEachFunctionsToNumber == Each([{1} -> 1])
EEachFunctionsFromEmptyToNat == Each([{} -> Nat])
EEachRecords == Each([a : {1}, b : Nat])
EEachProduct == Each({1} \X Nat)
EEachProductFirst == Each(Nat \X Int)
EEachProductEmpty == Each({} \X Nat)
EEachCap == Each(Nat \cap Int)
EEachCapOne == Each((SUBSET {1}) \cap (SUBSET Nat))
EEachCapOther == Each((SUBSET Nat) \cap (SUBSET {1}))
EEachCup == Each(Nat \cup Int)
EEachCupOne == Each({1} \cup Nat)
EEachCupOther == Each(Nat \cup {1})
EEachDiff == Each(Nat \ {0})
EEachDiffOne == Each((SUBSET {1}) \ (SUBSET Nat))
EEachFilter == Each({x \in Nat : x > 5})
EEachFilterNotBoolean == Each({s \in SUBSET {1} : 5})
EEachFilterTuple == Each({<<a, b>> \in Nat \X Nat : a = b})
EEachFilterTupleLength == Each({<<a, b>> \in {1} \X {1} \X {1} : a = b})
EEachFilterFails == Each({s \in SUBSET {1} : 1 \div 0 = 1})
EEachLargePower == Each(SUBSET (1..40))
EEachLargeFunctions == Each([1..30 -> 1..30])
EEachLargeProduct == Each((1..100000) \X (1..100000))
EEachLargeRange == Each(0..2147483647)

ESizePowerOfNat == Size(SUBSET Nat)
ESizeLargePower == Size(SUBSET (1..40))
ESizeLargeFunctions == Size([1..30 -> 1..30])
ESizeLargeProduct == Size((1..100000) \X (1..100000))
ESizeLargeRecords == Size([a : 1..100000, b : 1..100000])
ESizeFunctionsToNat == Size([{1} -> Nat])
ESizeCap == Size(Nat \cap Int)
ESizeDiff == Size(Nat \ {0})
ESizeCup == Size(Nat \cup Int)
ESizeFilter == Size({x \in Nat : x > 5})
ESizeNat == Size(Nat)
ESizeString == Size(STRING)
ESizeOfFunctionsEqual == [1..30 -> 1..30] = [1..30 -> 1..30]
ESizeLargePowerEqual == SUBSET (1..40) = SUBSET (1..40)

EFunctionOverCap == [x \in Nat \cap Int |-> x]
EFunctionOverCapApply == [x \in Nat \cap Int |-> x][3]
EFunctionTwoDomains == [x \in Nat, y \in Nat |-> x] = 1
EFunctionOneDomain == [x \in SUBSET Nat |-> x] = 1
EFunctionOverFilterEqual == [x \in {n \in Nat : n < 2} |-> x] = <<1>>
EFunctionLazyAsTuple == <<1>> = [x \in Nat |-> x]
EFunctionLazyAsRecord == [a |-> 1] = [x \in Nat |-> x]
EFunctionLazyTuplePattern == {<<a, b>> \in {[x \in Nat |-> x]} : TRUE}
EFunctionLazyPowerTuplePattern == {<<a, b>> \in {[x \in SUBSET {1} |-> x]} : TRUE}
EFunctionLazyInProduct == [x \in Nat |-> x] \in Nat \X Nat
EFunctionLazyInRecords == [x \in Nat |-> x] \in [a : Nat]
EFunctionPartlyLazy == [x \in {1}, y \in SUBSET {1} |-> x]

ESubsetLazy == (Nat \cap Int) \subseteq Int
ESubsetDiff == (Nat \ {0}) \subseteq Int
ESubsetFunctions == [{1} -> Nat] \subseteq [{1} -> Int]
EChooseLazy == CHOOSE x \in Nat \ {0} : TRUE
EChooseFunctions == CHOOSE f \in [{1} -> Nat] : TRUE
EChoosePower == CHOOSE s \in SUBSET Nat : TRUE
EChooseLargePower == CHOOSE s \in SUBSET (1..30) : s # {}
EMapLazy == {x : x \in Nat \cap Int}

EUnionOfLazy == UNION {Nat \cap Int}
EUnionWithNumberLater == UNION {{1}, 2}
EUnionWithFilter == UNION {{x \in Nat : x < 2}}
EUnionMemberLater == 2 \in UNION {1..1, {x \in Nat : x = 2}}

EInCap == -1 \in (Nat \cap Int)
EInCup == "a" \in (Nat \cup {"a"})
EInCupOtherOrder == "a" \in ({"a"} \cup Nat)
EInModel == 1 \in model
EInTypedModel == 1 \in t_one
ETypedEqualOtherType == t_one = u_one
ETypedOrder == {t_one, u_one}
ETypedOrderNumber == {t_one, 1}
ETypedOrderModel == {t_one, model}
ETypedInPower == {t_one} \in SUBSET {u_one}
EModelDomain == DOMAIN model
EModelField == model.a
EModelExcept == [model EXCEPT ![1] = 1]
EModelCondition == IF model THEN 1 ELSE 2
EModelQuantified == \E x \in model : TRUE
EModelUnion == {1} \cup model
EModelCap == {1} \cap model
EModelPower == SUBSET model
=======================================================================
