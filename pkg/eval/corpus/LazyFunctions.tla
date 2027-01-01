------------------------ MODULE LazyFunctions ------------------------
(* A function stays unevaluated when its domain is neither an explicit  *)
(* set nor an interval, and when it is applied where it is written.     *)
EXTENDS Integers

Boom == 1 \div 0
Next == [x \in Nat |-> x + 1]
Add == [x, y \in Nat |-> x + y]
Mixed == [x \in Nat, y \in {1, 2} |-> x * y]
Swap == [<<a, b>> \in Nat \X Nat |-> <<b, a>>]
PairAnd == [<<a, b>> \in Nat \X Nat, c \in Nat |-> a + b + c]
OverPower == [s \in SUBSET {1, 2} |-> s \cup {3}]

EPrint == [x \in Nat |-> x + 1]
EPrintTwo == [x, y \in Nat |-> x + y]
EPrintTwoBounds == [x \in Nat, y \in {1, 2} |-> x * y]
EPrintPattern == [<<a, b>> \in Nat \X Nat |-> a]
EPrintPatternAnd == [<<a, b>> \in Nat \X Nat, c \in Int |-> a]
EPrintOverPower == [s \in SUBSET {1, 2} |-> s]
EPrintOverPowerFails == [s \in SUBSET {1, 2} |-> 1 \div 0]
EPrintOverProduct == [p \in {1, 2} \X {1} |-> p[1]]
EPrintOverFunctions == [f \in [{1} -> {1, 2}] |-> f[1]]
EPrintOverRecords == [r \in [a : {1, 2}] |-> r.a]
EPrintOverUnion == [x \in UNION {{1, 2}, {3}} |-> x]
EPrintOverFilter == [x \in {y \in Nat : y < 2} |-> x]
EPrintNumeralBody == [x \in Nat |-> 7]
EPrintOverNumberPower == [x \in SUBSET 1 |-> x]
EPrintInTuple == <<[x \in Nat |-> x], 1>>
EPrintInRecord == [a |-> [x \in Nat |-> x]]

EApply == Next[41]
EApplyOutside == Next[-1]
EApplyString == Next["a"]
EApplyTwo == Add[1, 2]
EApplyTwoOutside == Add[1, -2]
EApplyTwoOutsideFirst == Add[-1, -2]
EApplyTwoTuple == Add[<<3, 4>>]
EApplyTwoNumber == Add[1]
EApplyMixed == Mixed[7, 2]
EApplyMixedOutside == Mixed[7, 3]
EApplyPattern == Swap[<<1, 2>>]
EApplyPatternArguments == Swap[1, 2]
EApplyPatternLength == Swap[<<1, 2, 3>>]
EApplyPatternNumber == Swap[1]
EApplyPatternAnd == PairAnd[<<1, 2>>, 3]
EApplyPatternAndOutside == PairAnd[<<1, -2>>, 3]
EApplyPatternAndNumber == PairAnd[1, 3]
EApplyOverPower == OverPower[{2}]
EApplyOverPowerOutside == OverPower[{5}]
EApplyBodyFails == [x \in Nat |-> 1 \div x][0]
EApplyPatternWrongInside == [<<a, b>> \in [{1} -> Nat] |-> a][<<1>>]

EWritten == [x \in 1..3 |-> 1 \div (x - 2)][1]
EWrittenReached == [x \in 1..3 |-> 1 \div (x - 2)][2]
EWrittenGood == [x \in 1..3 |-> 1 \div (x - 2)][3]
EWrittenNotFirst == (IF TRUE THEN [x \in 1..3 |-> 1 \div (x - 2)] ELSE 1)[3]
EWrittenOutside == [x \in 1..3 |-> 1 \div (x - 2)][4]
EWrittenTwo == [x, y \in 1..3 |-> x \div (y - 1)][3, 2]
EWrittenDefinition == LET f == [x \in 1..3 |-> 1 \div (x - 2)] IN f[3]
EWrittenDefinitionUsed == LET f == [x \in 1..3 |-> 1 \div (x - 2)] IN f[3] + f[3]
EWrittenParameter == LET F(g) == g[3] IN F([x \in 1..3 |-> 1 \div (x - 2)])
EWrittenExcept == [[x \in 1..3 |-> 1 \div (x - 2)] EXCEPT ![2] = 0][3]
EWrittenNested == [x \in 1..2 |-> [y \in 1..2 |-> 1 \div (y - 1)]][1][2]
EWrittenInSet == LET f == [x \in 0..1 |-> 1 \div x] IN {f[1]}
EWrittenTuplePattern == [<<a, b>> \in {<<1, 2>>, <<3>>} |-> a][<<1, 2>>]
EWrittenTuplePatternLength == [<<a, b>> \in {<<1, 2>>, <<3>>} |-> a][<<3>>]

EDomain == DOMAIN Next
EDomainTwo == DOMAIN Add
EDomainMixed == DOMAIN Mixed
EDomainPattern == DOMAIN Swap
EDomainPatternAnd == DOMAIN PairAnd
EDomainOverPower == DOMAIN OverPower

EEqual == Next = Next
EEqualOverPower == OverPower = [s \in SUBSET {1, 2} |-> {3} \cup s]
EEqualBuilt == [p \in {1} \X {2} |-> 3] = [p \in {<<1, 2>>} |-> 3]
EEqualNumber == OverPower = 1
EInFunctionSet == [x \in Nat |-> 1] \in [Nat -> {1}]
EInFunctionSetBuilt == [s \in SUBSET {1} |-> 1] \in [SUBSET {1} -> Nat]
EInFunctionSetOther == [x \in Nat |-> x] \in [{1} -> Nat]
EInSet == {[x \in Nat |-> 1], [x \in Nat |-> 2]}
EInSetOne == {[x \in Nat |-> 1]}
EInSetBuilt == {[s \in SUBSET {1} |-> 1], [s \in SUBSET {1} |-> 0]}
ETupleValue == [x \in {n \in 1..2 : TRUE} |-> x] = <<1, 2>>
ERecordSelect == [x \in UNION {{"a"}, {"b"}} |-> x].a
ESelectOnLazy == Next.a
EApplyLazyOfLazy == [x \in Nat |-> [y \in Nat |-> x - y]][5][3]
======================================================================
