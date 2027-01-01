-------------------------- MODULE Selections --------------------------
(* Labels, parts of definitions, and the names of facts.                 *)
EXTENDS Integers

CONSTANT Size

Boom == 1 \div 0
Parts(x) == /\ first :: x > 1
            /\ second :: x + 10 = 12
Sum(x, y) == (x + y) * 2
Branch(c) == IF c THEN yes :: 1 ELSE no :: 2
Bound(S) == \A x \in S : body(x) :: x > 2
Choice == CHOOSE x \in 1..5 : x > 2
Locals == LET y == 6 IN y + 1
Shape == [a |-> 1, b |-> 2 + 3]
Square == [x \in 1..3 |-> x * x]

ASSUME Positive == Size > 0
ASSUME NotBoolean == TRUE \/ 5
ASSUME Size = Size
THEOREM Simple == 1 + 1 = 2
THEOREM False == 1 = 2
THEOREM Wrong == Boom = 1
THEOREM Sequent == ASSUME NEW n \in Nat, n > 1 PROVE n > 0

ELabel == lab :: 3
ELabelPath == Parts(2)!first
ELabelPathSecond == Parts(2)!second
ELabelIf == <<Branch(TRUE)!yes, Branch(TRUE)!no>>
ELabelBound == Bound({1})!body(5)
ELabelWhole == Parts(2)
EPartFirst == Parts(3)!1
EPartSecond == Parts(3)!2
EPartOperand == Sum(4, 5)!1
EPartOperandDeep == Sum(4, 5)!1!2
EPartOperandArrows == Sum(4, 5)!<<!>>
EPartWhole == Sum(4, 5)!:
EPartBound == Bound({1})!1
EPartBody == Bound({1})!(7)
EPartBodyAt == LET Test(P(_, _)) == <<P({}, 2), P({}, 3)>> IN Test(Bound!@)
EPartChoose == Choice!1
EPartChooseBody == Choice!(2)
EPartLet == Locals!1
EPartRecord == Shape!2
EPartFunctionBody == Square!(5)
EPartIf == Branch(FALSE)!3
EPartFails == Wrong!1
EPartInMap == {Sum(n, 1)!1 : n \in 1..3}
EPartArgumentFails == Sum(4, Boom)!1!1

EAssumption == Positive
EAssumptionPart == Positive!1
ENotBoolean == NotBoolean
ETheorem == Simple
ETheoremFalse == False
ETheoremWrong == Wrong
ETheoremPart == Simple!1
ETheoremNegated == ~Simple
=======================================================================
