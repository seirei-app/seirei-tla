--------------------------- MODULE Choices ---------------------------
(* CHOOSE takes the first match in an order that depends on the kind of *)
(* the set. Strings and untyped model values order by their first use.  *)
EXTENDS Integers

CONSTANTS late, early, t_two, t_one, Models, Typed, Number

Boom == 1 \div 0
Mentioned == <<"zulu", "mike", "alpha">>

EExplicit == CHOOSE x \in {3, 1, 2} : TRUE
EExplicitSecond == CHOOSE x \in {3, 1, 2} : x > 1
ERange == CHOOSE x \in 4..9 : x % 4 = 3
ENoMatch == CHOOSE x \in 1..3 : x > 3
EEmpty == CHOOSE x \in {} : TRUE
EStops == CHOOSE x \in 0..3 : IF x = 1 THEN TRUE ELSE x > 1 /\ Boom = 1
EReaches == CHOOSE x \in 0..3 : 1 \div (x - 1) = 5
ENumber == CHOOSE x \in 1..3 : x
ESetFails == CHOOSE x \in Boom : TRUE
EOfNumber == CHOOSE x \in 1 : TRUE
EOfTuple == CHOOSE x \in <<1>> : TRUE
EOfNat == CHOOSE x \in Nat : x > 3
EOfInt == CHOOSE x \in Int : TRUE
EOfString == CHOOSE x \in STRING : TRUE
EOfFilterOfNat == CHOOSE x \in {y \in Nat : y > 3} : TRUE
EUnbounded == CHOOSE x : x = 1
EUnboundedNotIn == CHOOSE x : x \notin {1}
EUnboundedTuple == CHOOSE <<x, y>> : x = y

EStrings == CHOOSE s \in {"alpha", "mike", "zulu"} : TRUE
EStringsSecond == CHOOSE s \in {"alpha", "mike", "zulu"} : s # "zulu"
EStringsMentionedHere == CHOOSE s \in {"yankee", "bravo"} : TRUE
EStringsOfName == CHOOSE s \in {"yankee", "Mentioned", "Boom"} : TRUE
EStringsOfOperator == CHOOSE s \in {"yankee", "\\in", "TRUE"} : TRUE
EStringsOfModel == CHOOSE s \in {"zulu", "early", "late"} : TRUE
EModels == CHOOSE m \in {early, late} : TRUE
EModelsOfSet == CHOOSE m \in Models : TRUE
EModelsSecond == CHOOSE m \in Models : m # late
ETypedModels == CHOOSE m \in Typed : TRUE
ETypedModelsExplicit == CHOOSE m \in {t_one, t_two} : TRUE
EModelAndNumber == CHOOSE m \in {1, late} : TRUE
EModelAndString == CHOOSE m \in {"zulu", late} : TRUE
EBooleans == CHOOSE b \in BOOLEAN : TRUE

ESets == CHOOSE s \in {{2}, {1, 2}, {1, 3}} : TRUE
ESetsBySize == CHOOSE s \in {{1, 2}, {3}} : TRUE
ESetsSecond == CHOOSE s \in {{2, 3}, {1, 5}} : TRUE
ETuples == CHOOSE p \in {<<2, 1>>, <<1, 9>>} : TRUE
ETuplesByLength == CHOOSE p \in {<<1, 1>>, <<7>>} : TRUE
ERecords == CHOOSE r \in {[a |-> 2], [a |-> 1]} : TRUE
ERecordsTwoFields == CHOOSE r \in {[b |-> 1, a |-> 2], [a |-> 1, b |-> 2]} : TRUE
ERecordsOtherFields == CHOOSE r \in {[b |-> 1], [a |-> 1]} : TRUE
EFunctions == CHOOSE f \in {[x \in {1, 3} |-> 2], [x \in {1, 3} |-> 1]} : TRUE
EFunctionsOtherDomain == CHOOSE f \in {[x \in {5} |-> 1], [x \in {4} |-> 1]} : TRUE

EPower == CHOOSE s \in SUBSET {1, 2, 3} : TRUE
EPowerNotEmpty == CHOOSE s \in SUBSET {1, 2, 3} : s # {}
EPowerPair == CHOOSE s \in SUBSET {1, 2, 3} : 3 \in s /\ s # {3}
EPowerStrings == CHOOSE s \in SUBSET {"alpha", "zulu"} : s # {}
EFunctionSet == CHOOSE f \in [{1, 2} -> {5, 4}] : TRUE
EFunctionSetSecond == CHOOSE f \in [{1, 2} -> {5, 4}] : f[1] # f[2]
EFunctionSetStrings == CHOOSE f \in [{"alpha", "zulu"} -> {1, 2}] : f["alpha"] # f["zulu"]
ERecordSet == CHOOSE r \in [b : {1, 2}, a : {1, 2}] : r.a # r.b
ERecordSetFirst == CHOOSE r \in [b : {2, 1}, a : {"zulu", "alpha"}] : TRUE
EProduct == CHOOSE p \in {1, 2} \X {1, 2} : p[1] # p[2]
EProductOfThree == CHOOSE p \in {1, 2} \X {1, 2} \X {1, 2} : p[1] + p[2] + p[3] = 4
EUnion == CHOOSE x \in UNION {{3, 4}, {2}} : TRUE
EUnionOfPowers == CHOOSE x \in UNION {SUBSET {3}, SUBSET {2}} : x # {}
ECup == CHOOSE x \in (SUBSET {3}) \cup (SUBSET {2}) : x # {}
ECap == CHOOSE x \in (SUBSET {2, 3}) \cap (SUBSET {1, 2, 3}) : x # {}
EDiff == CHOOSE x \in (SUBSET {2, 3}) \ {{}} : TRUE
EFilter == CHOOSE x \in {s \in SUBSET {1, 2} : s # {}} : TRUE
EMap == CHOOSE x \in {-y : y \in 1..3} : TRUE
EEmptyFunctionSet == CHOOSE f \in [{1} -> {}] : TRUE
EFromEmptyFunctionSet == CHOOSE f \in [{} -> {1}] : TRUE
EMixed == CHOOSE x \in {1, "zulu"} : TRUE
EMixedOverPower == CHOOSE x \in (SUBSET {1}) \cup {1} : TRUE

ETuplePattern == CHOOSE <<a, b>> \in {<<1, 2>>, <<2, 1>>} : a > b
ETuplePatternLength == CHOOSE <<a, b>> \in {<<1>>} : TRUE
ETuplePatternNumber == CHOOSE <<a, b>> \in {1} : TRUE
ETuplePatternFunction == CHOOSE <<a, b>> \in {[i \in 1..2 |-> i]} : TRUE
ETuplePatternBody == CHOOSE <<a, b>> \in {<<1, 2>>} : a
ETuplePatternNoMatch == CHOOSE <<a, b>> \in {1} \X {2} : a = b

ENested == CHOOSE x \in 1..5 : x = (CHOOSE y \in 3..5 : TRUE) + 1
EOuterVariable == {CHOOSE y \in 1..5 : y > x : x \in 1..3}
EMaximum == LET Max(S) == CHOOSE x \in S : \A y \in S : y <= x IN Max({3, 9, 4})

EConstant == Number + 1
EConstantSet == Models
EConstantTyped == Typed
EModelEqual == late = late
EModelDifferent == late = early
EModelNumber == late = 1
EModelString == late = "late"
EModelSet == {late} = {1}
ETypedEqual == t_one = t_two
ETypedOther == t_one = late
ETypedNumber == t_one = 1
ETypedString == t_one = "t_one"
ETypedInNumbers == t_one \in {1, 2}
EModelInNat == late \in Nat
ETypedInNat == t_one \in Nat
EModelApply == late[1]
EModelPlus == late + 1
EModelLess == late < 1
EModelSetOfMixed == {late, 1, "zulu"}
EModelPowerMember == late \in SUBSET {1}
EModelInString == late \in STRING
EModelFunction == [x \in Models |-> x]
EModelSubset == late \subseteq {1}
=======================================================================
