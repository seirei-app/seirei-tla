-------------------------- MODULE Comparisons --------------------------
(* = and the order inside a set, for values of every pair of kinds.       *)
EXTENDS Integers

CONSTANT model

EBooleanNumber == TRUE = 1
EBooleanString == TRUE = "TRUE"
EBooleanSet == TRUE = {TRUE}
EBooleanTuple == TRUE = <<>>
EBooleanModel == TRUE = model
ENumberBoolean == 1 = TRUE
ENumberString == 1 = "1"
ENumberSet == 1 = {1}
ENumberRange == 1 = 1..1
ENumberTuple == 1 = <<1>>
ENumberRecord == 1 = [a |-> 1]
ENumberFunction == 1 = [x \in {3} |-> 1]
ENumberNat == 1 = Nat
ENumberModel == 1 = model
EStringNumber == "1" = 1
EStringBoolean == "TRUE" = TRUE
EStringSet == "a" = {"a"}
EStringTuple == "a" = <<"a">>
EStringRecord == "a" = [a |-> 1]
EStringString == "a" = "b"
EStringStringSet == "a" = STRING
ESetBoolean == {} = FALSE
ESetTuple == {} = <<>>
ESetRecord == {1} = [a |-> 1]
ESetString == {"a"} = "a"
ERangeNumber == 1..3 = 2
ERangeTuple == 1..3 = <<1, 2, 3>>
ERangeString == 1..3 = "a"
ERangeRange == 1..3 = 1..3
ERangeSetOfStrings == 1..2 = {"a", "b"}
ETupleTuple == <<1, 2>> = <<1, 3>>
ETupleLength == <<1, 2>> = <<1>>
ETupleLengthKinds == <<1, "a">> = <<"a">>
ETupleKinds == <<1, "a">> = <<1, 2>>
ETupleKindsNotReached == <<1, "a">> = <<2, 2>>
ETupleSet == <<>> = {}
ETupleBoolean == <<TRUE>> = TRUE
ETupleString == <<>> = ""
ERecordRecord == [a |-> 1, b |-> 2] = [b |-> 2, a |-> 1]
ERecordOtherFields == [a |-> 1] = [b |-> 1]
ERecordOtherKinds == [a |-> 1] = [a |-> "x"]
ERecordNumber == [a |-> 1] = 1
ERecordSet == [a |-> 1] = {}
ERecordTuple == [a |-> 1] = <<1>>
EFunctionNumber == [x \in {3} |-> 1] = 1
EFunctionFunction == [x \in {3} |-> 1] = [x \in {3} |-> 2]
EFunctionTuple == [x \in {3} |-> 1] = <<1>>
EPowerNumber == SUBSET {1} = 1
EPowerSet == SUBSET {1} = {{1}, {}}
EPowerPower == SUBSET {1} = SUBSET {2}
EPowerKinds == SUBSET {1} = SUBSET {"a"}
ENatNumber == Nat = 1
ENatString == Nat = "Nat"
ENatModel == Nat = model
EIntNat == Int = Nat
EStringSetNat == STRING = Nat
EFunctionSetNumber == [{1} -> {1}] = 1
EFunctionSetSame == [{1} -> {1}] = [{1} -> {1}]
ERecordSetNumber == [a : {1}] = 1
ERecordSetSame == [a : {1}] = [a : {1}]
EProductNumber == {1} \X {1} = 1
EProductSame == {1} \X {2} = {1} \X {2}
EModelTuple == model = <<>>
ENotEqualKinds == 1 # "a"
ENotEqualModel == 1 # model

EOrderBooleanNumber == {TRUE, 1}
EOrderNumberBoolean == {1, TRUE}
EOrderStringNumber == {"a", 1}
EOrderNumberString == {1, "a"}
EOrderSetNumber == {{1}, 1}
EOrderNumberSet == {1, {1}}
EOrderTupleNumber == {<<1>>, 1}
EOrderNumberTuple == {1, <<1>>}
EOrderRecordTuple == {[a |-> 1], <<1>>}
EOrderTupleRecord == {<<1>>, [a |-> 1]}
EOrderRecordNumber == {[a |-> 1], 1}
EOrderFunctionNumber == {[x \in {3} |-> 1], 1}
EOrderNumberFunction == {1, [x \in {3} |-> 1]}
EOrderNatNumber == {Nat, 1}
EOrderNumberNat == {1, Nat}
EOrderNatInt == {Int, Nat}
EOrderStringSetNat == {STRING, Nat}
EOrderRangeNumber == {1..2, 1}
EOrderNumberRange == {1, 1..2}
EOrderPowerNumber == {SUBSET {1}, 1}
EOrderModelNumber == {1, model}
EOrderModelSet == {{1}, model, {}}
EOrderModelTuple == {<<1>>, model}
EOrderModelBoolean == {TRUE, model, FALSE}
EOrderModelString == {"a", model}
EOrderTuples == {<<2>>, <<1, 1>>, <<>>, <<1>>}
EOrderTupleKinds == {<<1>>, <<"a">>}
EOrderTupleKindsByLength == {<<1, 2>>, <<"a">>}
EOrderSets == {{3}, {1, 2}, {}, 1..3}
EOrderSetKinds == {{1}, {"a"}}
EOrderSetKindsBySize == {{1, 2}, {"a"}}
EOrderRecords == {[a |-> 2], [b |-> 1], [a |-> 1]}
EOrderRecordSizes == {[a |-> 1, b |-> 1], [b |-> 1]}
EOrderNegative == {1, -1, 0}
EOrderStrings == {"b", "a", "model"}
EOrderFunctions == {[x \in {1, 3} |-> 1], [x \in {0, 1} |-> 2], [x \in {0, 1} |-> 1]}
========================================================================
