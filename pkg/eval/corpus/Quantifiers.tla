------------------------- MODULE Quantifiers -------------------------
(* \A and \E: the order of the values, where they stop, and bounds of   *)
(* every form. The first variable turns fastest.                        *)
EXTENDS Integers

Boom == 1 \div 0
Pairs == {<<1, 2>>, <<3, 4>>}

EAll == \A x \in 1..3 : x > 0
EAllFalse == \A x \in 1..3 : x < 3
EAllEmpty == \A x \in {} : Boom = 1
EAllStops == \A x \in 1..3 : IF x = 2 THEN FALSE ELSE IF x = 3 THEN Boom = 1 ELSE TRUE
EAllReaches == \A x \in 1..3 : IF x = 3 THEN Boom = 1 ELSE TRUE
EAllNumber == \A x \in {1, 2} : x
EAllNumberLater == \A x \in 1..3 : IF x = 2 THEN x ELSE TRUE
EAllNumberNotReached == \A x \in 1..3 : IF x = 1 THEN FALSE ELSE x
EExists == \E x \in 1..3 : x = 2
EExistsFalse == \E x \in 1..3 : x = 4
EExistsEmpty == \E x \in {} : TRUE
EExistsStops == \E x \in 1..3 : IF x = 2 THEN TRUE ELSE x = 3 /\ Boom = 1
EExistsReaches == \E x \in 1..3 : 1 \div (x - 2) = 5
EExistsString == \E x \in {"a"} : x

ETwoVariables == \A x, y \in 1..2 : x + y < 4
ETwoBounds == \E x \in 1..2, y \in 3..4 : x * y = 8
EFirstTurnsFastest == \E x \in 1..2, y \in 1..2 : IF x = 2 /\ y = 1 THEN TRUE ELSE IF y = 2 THEN Boom = 1 ELSE FALSE
EFirstTurnsFastestShared == \E x, y \in 1..2 : IF x = 2 /\ y = 1 THEN TRUE ELSE IF y = 2 THEN Boom = 1 ELSE FALSE
ESecondEmpty == \A x \in 1..2, y \in {} : Boom = 1
EFirstEmptySecondInfinite == \A x \in {}, y \in Nat : FALSE
EFirstEmptySecondFails == \A x \in {}, y \in Boom : FALSE
EFirstInfiniteSecondFails == \A x \in Nat, y \in Boom : FALSE
ENested == \A x \in 1..3 : \E y \in 1..3 : x + y = 4
ENestedDependent == \A x \in 1..3 : \E y \in 1..x : y = x
ENestedShadowFree == \E x \in {1} : \E y \in {x + 1} : \E z \in {x + y} : z = 3
EThreeBounds == \E x \in 1..2, y \in 1..2, z \in 1..2 : x + y + z = 6

ETuplePattern == \A <<a, b>> \in Pairs : b = a + 1
ETuplePatternMixed == \E <<a, b>> \in Pairs, c \in 5..6 : a + b + c = 13
ETuplePatternWrongLength == \A <<a, b>> \in {<<1, 2, 3>>} : TRUE
ETuplePatternNotTuple == \A <<a, b>> \in {1} : TRUE
ETuplePatternFunction == \A <<a, b>> \in {[i \in 1..2 |-> i]} : a + b = 3
ETuplePatternProduct == \A <<a, b>> \in (1..2) \X (3..4) : a < b
ETuplePatternLaterWrong == \E <<a, b>> \in {<<1, 2>>, <<3>>} : a = 3
ETuplePatternOne == \E <<a>> \in {<<1>>, <<2>>} : a = 2

EOverNat == \A x \in Nat : x < 3
EOverInt == \E x \in Int : TRUE
EOverString == \E x \in STRING : TRUE
EOverNumber == \E x \in 5 : TRUE
EOverTuple == \E x \in <<1, 2>> : TRUE
EOverFunction == \E x \in [y \in {1} |-> y] : TRUE
EOverBoolean == \A x \in BOOLEAN : x \/ ~x
EOverPowerset == \E s \in SUBSET {1, 2, 3} : s = {1, 3}
EOverFunctionSet == \E f \in [{1, 2} -> {3, 4}] : f[1] = 4 /\ f[2] = 3
EOverRecordSet == \E r \in [a : {1, 2}, b : {3}] : r.a = 2 /\ r.b = 3
EOverProduct == \A p \in {1, 2} \X {3} : p[2] = 3
EOverUnion == \E x \in UNION {{1}, {2, 3}} : x = 3
EOverFilterOfNat == \E x \in {y \in Nat : y < 3} : TRUE
EOverNatRecords == \E r \in [a : Nat] : TRUE
EDomainFails == \E x \in Boom : TRUE
EDomainWithVariable == \E x \in {{1, 2}, {3}} : \A y \in x : y = 3

EUnboundedAll == \A x : x = x
EUnboundedExists == \E x : x = 1
EUnboundedNotReached == FALSE /\ \E x : x = 1
EUnboundedTwo == \A x, y : x = y
EBoundNameInMessage == \A longName \in {1, 2} : longName + 1
======================================================================
