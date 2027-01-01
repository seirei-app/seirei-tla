---------------------------- MODULE Logic ----------------------------
(* Which operands the logical operators evaluate, in which order, and   *)
(* what they say about an operand that is not a boolean.                *)
EXTENDS Integers

Boom == 1 \div 0
Late == CHOOSE x \in {} : TRUE

EAndBothTrue == TRUE /\ TRUE
EAndStopsAtFalse == FALSE /\ Boom = 1
EAndReachesRight == TRUE /\ Boom = 1
EAndLeftFails == Boom = 1 /\ FALSE
EAndLeftNumber == 1 /\ FALSE
EAndRightNumber == TRUE /\ 2
EAndRightNumberNotReached == FALSE /\ 2
EAndLeftString == "a" /\ Boom = 1
EAndChain == TRUE /\ TRUE /\ FALSE /\ Boom = 1
EAndChainNumber == TRUE /\ {} /\ FALSE

EOrStopsAtTrue == TRUE \/ Boom = 1
EOrReachesRight == FALSE \/ Boom = 1
EOrLeftFails == Boom = 1 \/ TRUE
EOrLeftSet == {1} \/ TRUE
EOrRightTuple == FALSE \/ <<1>>
EOrRightTupleNotReached == TRUE \/ <<1>>
EOrBothFalse == FALSE \/ FALSE

EImpliesFalseStops == FALSE => Boom = 1
EImpliesReachesRight == TRUE => Boom = 1
EImpliesLeftRecord == [a |-> 1] => TRUE
EImpliesRightFunction == TRUE => [x \in {1, 3} |-> x]
EImpliesRightNotReached == FALSE => 7
EImpliesFalse == TRUE => FALSE
EImpliesNested == FALSE => (TRUE => Boom = 1)

EEquivEqual == FALSE <=> FALSE
EEquivDifferent == FALSE <=> TRUE
EEquivLeftNumber == 1 <=> TRUE
EEquivRightNumber == TRUE <=> 1
EEquivEvaluatesBothFirst == 1 <=> (Boom = 1)
EEquivSpelling == TRUE \equiv TRUE

ENotTrue == ~TRUE
ENotNumber == ~1
ENotSpelling == \lnot FALSE
ENotSet == \neg {1, 2}
ENotFails == ~(Boom = 1)
ENotPrecedence == ~FALSE /\ FALSE

EListAnd == /\ TRUE
            /\ 1 = 1
EListAndStops == /\ FALSE
                 /\ Boom = 1
EListAndReaches == /\ TRUE
                   /\ Boom = 1
                   /\ FALSE
EListAndNumber == /\ TRUE
                  /\ 1 + 1
EListAndNumberFirst == /\ "x"
                       /\ FALSE
EListAndOneItem == /\ 5
EListOr == \/ FALSE
           \/ 1 = 1
           \/ Boom = 1
EListOrReaches == \/ FALSE
                  \/ Boom = 1
EListOrNumber == \/ FALSE
                 \/ 3
                 \/ TRUE
EListOrAllFalse == \/ FALSE
                   \/ 1 = 2
EListNested == /\ \/ FALSE
                  \/ TRUE
               /\ \/ 1 = 2
                  \/ /\ TRUE
                     /\ 2 = 2
EListNestedNumber == \/ /\ TRUE
                        /\ <<>>
                     \/ TRUE

EIfTrue == IF TRUE THEN 1 ELSE Boom
EIfFalse == IF FALSE THEN Boom ELSE 2
EIfNumber == IF 1 THEN 1 ELSE 2
EIfString == IF "TRUE" THEN 1 ELSE 2
EIfConditionFails == IF Boom = 1 THEN 1 ELSE 2
EIfBranchFails == IF TRUE THEN Late ELSE 2
EIfNested == IF IF TRUE THEN FALSE ELSE TRUE THEN 1 ELSE IF TRUE THEN 2 ELSE 3
EIfDifferentKinds == IF TRUE THEN {1} ELSE "a"

ECaseFirstTrue == CASE TRUE -> 1 [] TRUE -> 2
ECaseSecond == CASE FALSE -> Boom [] TRUE -> 2
ECaseLaterNotReached == CASE TRUE -> 1 [] Boom = 1 -> 2
ECaseConditionFails == CASE FALSE -> 1 [] Boom = 1 -> 2
ECaseNone == CASE FALSE -> 1 [] 1 = 2 -> 2
ECaseOther == CASE FALSE -> 1 [] OTHER -> 3
ECaseOtherNotReached == CASE TRUE -> 1 [] OTHER -> Boom
ECaseOtherFails == CASE FALSE -> 1 [] OTHER -> Boom
ECaseNumber == CASE 1 -> 1 [] OTHER -> 3
ECaseNumberSecond == CASE FALSE -> 1 [] <<TRUE>> -> 2 [] OTHER -> 3
ECaseOneArm == CASE 2 > 1 -> "one"
ECaseNested == CASE FALSE -> 1 [] TRUE -> (CASE FALSE -> 2 [] OTHER -> 4)

ETrue == TRUE
EBoolean == BOOLEAN
EBooleanMember == TRUE \in BOOLEAN
EBooleanNumber == 1 \in BOOLEAN
EEqualBooleans == (1 = 1) = TRUE
EEqualEvaluatesBoth == FALSE = (Boom = 1)
ENotEqual == TRUE # FALSE
ENotEqualSpelling == TRUE /= TRUE
=======================================================================
