--------------------------- MODULE Records ---------------------------
(* Record constructors, fields, sets of records, and tuples.            *)
EXTENDS Integers

Boom == 1 \div 0
Point == [x |-> 1, y |-> 2]
Lazy == [s \in UNION {{"x"}, {"y"}} |-> s]

EField == Point.y
EFieldOrder == [y |-> 2, x |-> 1].x
EFieldMissing == Point.z
EFieldOfFunction == [s \in {"x", "y"} |-> s].x
EFieldOfFunctionMissing == [s \in {"x", "y"} |-> s].z
EFieldOfFunctionNumbers == [s \in {5, 7} |-> s].x
EFieldOfTuple == <<1, 2>>.x
EFieldOfEmptyTuple == <<>>.x
EFieldOfNumber == (5).x
EFieldOfSet == {1}.x
EFieldOfString == "abc".x
EFieldOfBoolean == (TRUE).x
EFieldOfNat == Nat.x
EFieldOfLazy == Lazy.y
EFieldFails == Boom.x
EFieldNested == [a |-> [b |-> 7]].a.b
EFieldOfFieldNumber == Point.x.y
EFieldValueFails == [x |-> 1, y |-> Boom].x
EFieldThenApply == [a |-> <<7, 8>>].a[2]
EFieldAsKey == Point["x"]
EFieldOfLongRecord == [name |-> "a long string to make this record longer than a line", other |-> "another long string"].missing

ERecordDuplicate == {[a |-> 1, b |-> 2], [b |-> 2, a |-> 1]}
ERecordOfLazy == [a |-> SUBSET {1}, b |-> Nat]
ERecordOneField == [a |-> 1]
ERecordKeywordsAsStrings == [x \in {"IF", "x"} |-> 1]
ERecordSet == [x : 1..2, y : {"a", "b"}]
ERecordSetFails == [x : Boom]
ERecordSetNumber == [x : 1]
ERecordSetNumberMember == [x |-> 1] \in [x : 1]
ERecordSetMember == Point \in [x : Nat, y : Nat]
ERecordSetSize == {r.x + r.y : r \in [x : 1..3, y : 1..2]}
ERecordSetEqual == [x : {1}, y : {2}] = [y : {2}, x : {1}]
ERecordSetOther == [x : {1}] = [y : {1}]
EFieldsOfSet == {r.x : r \in {Point, [Point EXCEPT !.x = 9]}}

ETuple == <<1, 2 + 3, "a">>
ETupleEmpty == <<>>
ETupleNested == <<<<1>>, <<2, <<3>>>>>>
ETupleFails == <<1, Boom>>
ETupleLast == <<1, 2, 3>>[3]
ETupleEqualProduct == <<1, 2>> \in {1} \X {2}
ETupleProductOne == {<<1, 2>>} = {1} \X {2}
EProductEmpty == {1} \X {}
EProductNumber == {1} \X 2
EProductNumberMember == <<1, 1>> \in {1} \X 2
EProductOfThree == <<1, 2, 3>> \in (1..3) \X (1..3) \X (1..3)
EProductGrouped == <<<<1, 2>>, 3>> \in ((1..3) \X (1..3)) \X (1..3)
EProductGroupedOther == <<1, 2, 3>> \in ((1..3) \X (1..3)) \X (1..3)
======================================================================
