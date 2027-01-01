-------------------------- MODULE Functions --------------------------
(* Functions that are built at once: constructors, application, DOMAIN  *)
(* and tuples and records as functions.                                 *)
EXTENDS Integers

Boom == 1 \div 0
Square == [x \in 1..3 |-> x * x]
Table == [x, y \in 1..2 |-> x * 10 + y]
Swap == [<<a, b>> \in {1, 2} \X {3, 4} |-> <<b, a>>]

EBuild == [x \in 1..3 |-> x * x]
EBuildStrings == [x \in {"b", "a"} |-> x]
EBuildFromZero == [x \in 0..2 |-> x]
EBuildNegative == [x \in -1..1 |-> x]
EBuildSet == [x \in {3, 1} |-> x]
EBuildSequenceSet == [x \in {2, 1} |-> x]
EBuildEmpty == [x \in {} |-> Boom]
EBuildEmptyRange == [x \in 3..1 |-> Boom]
EBuildFails == [x \in 0..2 |-> 1 \div x]
EBuildDomainFails == [x \in Boom |-> x]
EBuildTwo == [x, y \in 1..2 |-> x + y]
EBuildTwoBounds == [x \in 1..2, y \in {"a"} |-> x]
EBuildThree == [x \in {1}, y \in {2}, z \in {3} |-> x + y + z]
EBuildTuple == [<<a, b>> \in {<<1, 2>>, <<3, 4>>} |-> a + b]
EBuildTupleAndName == [<<a, b>> \in {<<1, 2>>}, c \in {3} |-> a + b + c]
EBuildTupleLength == [<<a, b>> \in {<<1, 2, 3>>} |-> a]
EBuildTupleNumber == [<<a, b>> \in {1} |-> a]
EBuildTupleFunction == [<<a, b>> \in {[i \in 1..2 |-> i]} |-> a + b]
EBuildTupleAndNameLength == [<<a, b>> \in {<<1>>}, c \in {3} |-> a]
EBuildOverNumber == [x \in 5 |-> x]
EBuildOverString == [x \in "abc" |-> x]
EBuildNested == [x \in 1..2 |-> [y \in 1..x |-> x * y]]
EBuildMixedDomain == [x \in {1, "a"} |-> x]
EBuildBooleans == [b \in BOOLEAN |-> ~b]
EBuildSets == [s \in {{1}, {}} |-> s]
EBuildMixedValues == [x \in 1..2 |-> IF x = 1 THEN "a" ELSE 1]

EApply == Square[2]
EApplyOutside == Square[4]
EApplyOutsideString == Square["a"]
EApplyArgumentFails == Square[Boom]
EApplyTwo == Table[2, 1]
EApplyTwoTuple == Table[<<2, 1>>]
EApplyTwoOutside == Table[3, 1]
EApplyTwoOne == Table[1]
EApplyPattern == Swap[<<1, 4>>]
EApplyPatternOutside == Swap[<<4, 1>>]
EApplyPatternTwoArguments == Swap[2, 3]
EApplySetFunction == [x \in {3, 1, 7} |-> x + 1][7]
EApplySetFunctionOutside == EBuildSet[2]
EApplyNested == EBuildNested[2][1]
EApplyNumber == 5[1]
EApplyNumberFailsFirst == 5[Boom]
EApplySet == {1}[1]
EApplyString == "abc"[1]
EApplyBoolean == TRUE[1]
EApplyNat == Nat[1]
EApplyFunctionFails == Boom[1]

EApplyTupleValue == <<4, 5, 6>>[2]
EApplyTupleZero == <<4, 5, 6>>[0]
EApplyTupleBeyond == <<4, 5, 6>>[4]
EApplyTupleString == <<4, 5, 6>>["a"]
EApplyTupleEmpty == <<>>[1]
EApplyTupleTwo == <<4, 5, 6>>[1, 2]
EApplyTupleEvaluatesAll == <<1, Boom>>[1]
EApplyRecord == [a |-> 1, b |-> 2]["b"]
EApplyRecordMissing == [a |-> 1, b |-> 2]["c"]
EApplyRecordNumber == [a |-> 1, b |-> 2][1]
EApplyRecordTwo == [a |-> 1]["a", "b"]
EApplyModelString == [x \in {"a", "b"} |-> x]["b"]
EApplyModelStringMissing == [x \in {"a", "b"} |-> x]["zz"]

EDomain == DOMAIN Square
EDomainEmpty == DOMAIN [x \in {} |-> x]
EDomainSet == DOMAIN EBuildSet
EDomainTwo == DOMAIN Table
EDomainPattern == DOMAIN Swap
EDomainTuple == DOMAIN <<7, 8>>
EDomainTupleEmpty == DOMAIN <<>>
EDomainRecord == DOMAIN [b |-> 1, a |-> 2]
EDomainNumber == DOMAIN 1
EDomainSetValue == DOMAIN {1}
EDomainString == DOMAIN "abc"
EDomainFails == DOMAIN Boom
EDomainOfDomain == DOMAIN [x \in DOMAIN <<1, 2>> |-> x]

EEqualTuple == [x \in 1..2 |-> x] = <<1, 2>>
EEqualTupleSet == [x \in {2, 1} |-> x] = <<1, 2>>
EEqualRecord == [x \in {"a", "b"} |-> x] = [a |-> "a", b |-> "b"]
EEqualRecordDifferent == [x \in {"a"} |-> x] = [a |-> "a", b |-> "b"]
EEqualEmpty == <<>> = [x \in {} |-> x]
EEqualEmptyRange == [x \in 1..0 |-> x] = <<>>
EEqualOtherDomain == [x \in 1..2 |-> x] = [x \in 0..1 |-> x]
EEqualFunctionSet == [x \in {1} |-> x] = {1}
EEqualTwo == Table = [p \in (1..2) \X (1..2) |-> p[1] * 10 + p[2]]
EEqualDomainKinds == [x \in {1} |-> x] = [x \in {"a"} |-> x]
EEqualTupleNumber == <<1>> = 1
EEqualTupleRecord == <<1>> = [a |-> 1]
EEqualEmptyTupleRecord == <<>> = [a |-> 1]

ECompose == [x \in 1..3 |-> Square[(Square[x] % 3) + 1]]
EFunctionInSet == {[x \in 1..2 |-> y] : y \in {2, 1}}
EFunctionOfFunctions == [f \in [{1} -> {1, 2}] |-> f[1]]
EFunctionOfFunctionsApplied == EFunctionOfFunctions[<<2>>]
======================================================================
