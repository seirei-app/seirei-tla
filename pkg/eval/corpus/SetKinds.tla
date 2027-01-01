--------------------------- MODULE SetKinds ---------------------------
(* Membership, inclusion, equality and printing for every kind of set.  *)
EXTENDS Integers

Plain == {3, 1, 2}
Range == 1..3
Power == SUBSET {1, 2}
Functions == [{1, 2} -> {3, 4}]
Records == [a : {1, 2}, b : BOOLEAN]
Product == {1, 2} \X {3, 4}
Joined == UNION {{1, 2}, {2, 5}}

EPrintExplicit == {3, 1, 2, 1}
EPrintEmpty == {}
EPrintRange == 2..5
EPrintRangeEmpty == 5..2
EPrintPower == SUBSET {2, 1}
EPrintPowerOfThree == SUBSET {1, 2, 3}
EPrintPowerOfEmpty == SUBSET {}
EPrintFunctions == [{1, 2} -> {3, 4}]
EPrintFunctionsFromEmpty == [{} -> {1}]
EPrintFunctionsToEmpty == [{1} -> {}]
EPrintRecords == [b : {1, 2}, a : {3}]
EPrintRecordsWithEmpty == [b : {1, 2}, a : {}]
EPrintProduct == {1, 2} \X {3, 4}
EPrintProductOfThree == {1} \X {2} \X {3, 4}
EPrintProductNested == ({1} \X {2}) \X {3}
EPrintJoined == UNION {{1, 2}, {2, 5}}
EPrintNat == Nat
EPrintInt == Int
EPrintString == STRING
EPrintPowerOfNat == SUBSET Nat
EPrintFunctionsToNat == [{1, 2} -> Nat]
EPrintFunctionsFromNat == [Nat -> {1}]
EPrintRecordsOfNat == [a : Nat, b : {1}]
EPrintProductOfNat == Nat \X {1}
EPrintUnionOfNat == Nat \cup {-1}
EPrintFilterOfNat == {x \in Nat : x < 3}
EPrintFilterOfPower == {s \in SUBSET {1, 2} : s # {}}
EPrintFilterOfProduct == {<<a, b>> \in {1, 2} \X {1, 2} : a < b}
EPrintIntersectionWithNat == (SUBSET {1, 2}) \cap (SUBSET {2, 3})
EPrintDifference == (SUBSET {1, 2}) \ (SUBSET {2})

EInExplicit == 2 \in Plain
EInExplicitNot == 4 \in Plain
ENotInExplicit == 4 \notin Plain
EInRange == 3 \in Range
EInRangeString == "a" \in Range
EInExplicitString == "a" \in Plain
EInEmptyString == "a" \in {}
EInNat == 0 \in Nat
EInNatNegative == -1 \in Nat
EInNatString == "a" \in Nat
EInInt == -1 \in Int
EInIntSet == {1} \in Int
EInString == "abc" \in STRING
EInStringNumber == 1 \in STRING
EInPower == {2, 1} \in Power
EInPowerNot == {2, 3} \in Power
EInPowerNumber == 1 \in Power
EInPowerOfNat == {1, 2} \in SUBSET Nat
EInPowerOfNatNegative == {1, -2} \in SUBSET Nat
EInPowerRange == 0..5 \in SUBSET Nat
EInPowerInfinite == Nat \in SUBSET Int
EInFunctions == [x \in {1, 2} |-> 3] \in Functions
EInFunctionsTuple == <<4, 3>> \in Functions
EInFunctionsOtherDomain == [x \in {1} |-> 3] \in Functions
EInFunctionsOtherValue == <<4, 5>> \in Functions
EInFunctionsNumber == 1 \in Functions
EInFunctionsToNat == <<1, 2>> \in [1..2 -> Nat]
EInFunctionsFromNat == [x \in Nat |-> 1] \in [Nat -> Nat]
EInRecords == [a |-> 1, b |-> TRUE] \in Records
EInRecordsOtherOrder == [b |-> TRUE, a |-> 2] \in Records
EInRecordsMissing == [a |-> 1] \in Records
EInRecordsExtra == [a |-> 1, b |-> TRUE, c |-> 1] \in Records
EInRecordsOtherValue == [a |-> 3, b |-> TRUE] \in Records
EInRecordsFunction == [x \in {"a", "b"} |-> IF x = "a" THEN 1 ELSE TRUE] \in Records
EInRecordsNumber == 1 \in Records
EInRecordsOfNat == [a |-> 7] \in [a : Nat]
EInProduct == <<1, 4>> \in Product
EInProductNot == <<4, 1>> \in Product
EInProductLength == <<1, 4, 1>> \in Product
EInProductNumber == 1 \in Product
EInProductFunction == [i \in 1..2 |-> i + i] \in {2} \X {4}
EInProductOfNat == <<1, 2>> \in Nat \X Nat
EInJoined == 5 \in Joined
EInJoinedPower == 2 \in UNION SUBSET {1, 2}
EInUnionOfNat == 5 \in UNION {Nat, {-1}}
EInCupWithNat == -1 \in (Nat \cup {-1})
EInCapWithNat == 1 \in (Nat \cap Int)
EInDifferenceWithNat == 1 \in (Int \ Nat)
EInDifferenceWithNatNegative == -1 \in (Int \ Nat)
EInFilterOfNat == 4 \in {x \in Nat : x % 2 = 0}
EInFilterOfNatNot == 3 \in {x \in Nat : x % 2 = 0}
EInFilterOfNatNumber == 3 \in {x \in Nat : x}
EInFilterOfNatOutside == "a" \in {x \in Nat : TRUE}
EInNumber == 1 \in 2
EInTuple == 1 \in <<1, 2>>
EInStringValue == "a" \in "abc"
EInRecordValue == 1 \in [a |-> 1]
EInFunctionValue == 1 \in [x \in {1, 2} |-> x]
EInLazyFunction == 1 \in [x \in Nat |-> x]
EInBooleanValue == 1 \in TRUE
EInSetOfSets == {1} \in {{2}, {1}}
EInSetOfMixedSets == 1 \in {{2}, {1}}

ESubsetExplicit == {1, 2} \subseteq {3, 2, 1}
ESubsetExplicitNot == {1, 4} \subseteq {3, 2, 1}
ESubsetEmpty == {} \subseteq 5
ESubsetRangeInRange == 2..3 \subseteq 1..4
ESubsetRangeInNat == 1..3 \subseteq Nat
ESubsetRangeInNatNot == -1..3 \subseteq Nat
ESubsetPower == Power \subseteq SUBSET {1, 2, 3}
ESubsetPowerNot == Power \subseteq SUBSET {1}
ESubsetFunctions == Functions \subseteq [{1, 2} -> Nat]
ESubsetRecords == Records \subseteq [a : Nat, b : BOOLEAN]
ESubsetProduct == Product \subseteq Nat \X Nat
ESubsetJoined == Joined \subseteq 1..5
ESubsetNat == Nat \subseteq Int
ESubsetNumber == 1 \subseteq {1}
ESubsetTuple == <<1>> \subseteq {1}
ESubsetFilterOfNat == {x \in Nat : x < 3} \subseteq Nat
ESubsetInNumber == {1} \subseteq 1
ESubsetMixed == {"a"} \subseteq {1}

EEqualExplicitRange == {1, 2, 3} = 1..3
EEqualEmptyRanges == 5..2 = {}
EEqualPower == SUBSET {1} = {{}, {1}}
EEqualFunctions == [{1} -> {2, 3}] = {<<2>>, <<3>>}
EEqualRecords == [a : {1}] = {[a |-> 1]}
EEqualProduct == {1} \X {2} = {<<1, 2>>}
EEqualJoined == Joined = {1, 2, 5}
EEqualNat == Nat = Nat
EEqualNatInt == Nat = Int
EEqualNatExplicit == Nat = {1}
EEqualExplicitNat == {1} = Nat
EEqualSetNumber == {1} = 1
EEqualSetString == {} = ""
EEqualPowerOfNat == SUBSET Nat = SUBSET Nat
EEqualFunctionSetsOfNat == [{1} -> Nat] = [{1} -> Nat]
EEqualStringSet == STRING = STRING
EEqualRangesDifferent == 1..2 = 1..3
=======================================================================
