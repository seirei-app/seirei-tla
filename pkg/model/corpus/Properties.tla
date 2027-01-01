----------------------------- MODULE Properties -----------------------------
(* Shapes of a PROPERTY. Each configuration names one of them, next to `SPECIFICATION Spec`. *)
EXTENDS Naturals

CONSTANTS Yes, Group, Number
VARIABLES x, ready

vars == <<x, ready>>
Init == x = 0 /\ ready = TRUE
Next == x' = (x + 1) % 3 /\ UNCHANGED ready
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)
OtherSpec == Init /\ [][Next]_vars
Replacement == x = 0 /\ [][Next]_vars

Small == x < 5
ReadyState == ready = TRUE
Step == x' # x
Live == <>(x = 1)
Three == 1 + 2
SmallNat == 1..2
Broken == 1 = "a"
Below(n) == x < n
Lasting(n) == [](x < n)
Change(n) == [][x' < n]_vars
Reach(n) == <>(x = n)
Identity(a) == a

Begin == Init
BeginInline == x = 0
Mixed == Init /\ []Small /\ [][Next]_vars /\ Live
MixedNested == (Small /\ (Init /\ []Small)) /\ ([][Step]_vars /\ (Live /\ WF_x(Next)))
Bulleted ==
  /\ Small
  /\ []Small
  /\ /\ [][Step]_vars
     /\ [](x < 7)
ByName == Mixed
Variable == ready
VariableInPart == ready /\ []ready
True == TRUE
False == FALSE
ConstantPart == Yes /\ []Small
NumberPart == Number /\ []Small
TruePart == TRUE /\ []Small
FalsePart == FALSE /\ []Small
ConstantInline == 1 + 1 = 2 /\ []Small
BrokenPart == Broken /\ []Small
Enabled == ENABLED Next

AlwaysState == [](x < 5)
AlwaysName == []Small
AlwaysCall == []Below(5)
AlwaysConstant == []Yes
AlwaysTrue == []TRUE
AlwaysAnd == [](Small /\ ready)
AlwaysLabel == [](first:: x < 5)
AlwaysLet == [](LET five == 5 IN x < five)
AlwaysEnabled == [](ENABLED Next)
AlwaysAlways == [][]Small
AlwaysLive == []Live
AlwaysImplies == [](Small => Live)
AlwaysBroken == []Broken
Square == [][Step]_vars
SquareOtherSubscript == [][Step]_x
SquareNested == []([Next]_vars)
SquareLabel == [](second:: [Next]_vars)
LabelSquare == third:: [][Next]_vars
LabelAlways == fourth:: []Small
LabelState == fifth:: Small
Angle == <><<Next>>_vars
AngleAlways == []<><<Next>>_vars
SquareAction == [Next]_vars
AngleAction == <<Next>>_vars
ActionName == Step
ActionInline == x' = x
ActionPrimed == Small'
ActionNot == ~[Next]_vars
ActionUnchanged == UNCHANGED x
LeadsTo == x = 0 ~> x = 1
Weak == WF_vars(Next)
Strong == SF_vars(Next)
Eventually == <>Small
EventuallyAlways == <>[]Small
NotLive == ~Live
Or == Live \/ []Small
OrStates == Small \/ ready
Implies == Live => []Small
ImpliesStates == Small => ready
IfFormula == IF Yes THEN []Small ELSE Live
Hidden == \EE z : []Small

LetFormula == LET five == 5 IN [](x < five)
LetWhole == LET id(a) == a IN id([]Small /\ Live)
LetPart == Small /\ (LET low == Small IN []low)

All == \A n \in 1..3 : [](x < n + 2)
AllCall == \A n \in 1..3 : Lasting(n)
AllChange == \A n \in {2, 3} : Change(n)
AllSquare == \A n \in {2, 3} : [][x' < n]_vars
AllReach == \A n \in 1..2 : Reach(n)
AllState == \A n \in 1..2 : x < n
AllMixed == \A n \in 1..2 : x < n /\ [](x < n + 2) /\ [][x' < n + 2]_vars /\ <>(x = n)
AllNested == \A n \in 1..2 : \A m \in n..2 : [](x < n + m)
AllTwo == \A n, m \in 1..2 : [](x < n + m)
AllTwoSets == \A n \in 1..2, m \in {"a", "b"} : [](x < n /\ m # "c")
AllTuple == \A <<n, m>> \in {<<1, 2>>, <<3, 4>>} : [](x < n + m)
AllGroup == \A g \in Group : [](x # g)
AllUnused == \A g \in Group : []Small
AllEmpty == \A n \in {} : [](x < n)
AllEmptyPart == []Small /\ \A n \in {} : [](x < n)
AllEmptyInner == \A n \in {2, 1} : \A m \in {k \in {1} : k < n} : [](x < m)
AllEmptyState == \A n \in {} : x < n
AllStateSet == \A n \in {x} : [](x < 5)
AllStateSetOfState == \A n \in {x} : n < 5
AllInfinite == \A n \in Nat : [](x < 5 \/ n = n)
AllNotASet == \A n \in Three : []Small
AllBroken == \A n \in {1, "a"} : []Small
AllTrue == \A n \in {1, 2} : TRUE
AllConstant == \A n \in {1, 2} : n < 5
AllAction == \A n \in {1, 2} : x' < n
AllBooleans == \A b \in BOOLEAN : [](b \/ Small)
AllBoolean == \A b \in {TRUE} : b /\ []Small
AllBooleanFalse == \A b \in BOOLEAN : b /\ []Small
AllElement == \A b \in {1} : b
AllLet == \A n \in 1..2 : LET m == n + 1 IN [](x < m)
AllPartly == \A n \in 1..2 : Lasting(n) /\ Small
AllThrough == \A n \in 1..2 : Identity(Lasting(n))
AllSum == \A n \in 1..2 : Lasting(n + 1)
Exists == \E n \in 1..2 : [](x < n)
ExistsState == \E n \in 1..2 : x < n
AllUnbounded == \A n : n = n

Call == Lasting(5)
CallNested == Identity(Identity(Lasting(Three)))
CallPart == Identity(Small) /\ Identity(Live)
Apply(Op(_), a) == Op(a)
CallOperator == Apply(Lasting, 4)
CallLambda == Apply(LAMBDA n : [](x < n), 4)
Both(a, b) == a /\ b
CallBoth == Both([]Small, Both(Live, Small))
RECURSIVE Again(_)
Again(n) == IF n = 0 THEN []Small ELSE Again(n - 1)
CallRecursive == Again(2)

ImplicationOfSpec == Spec => []Small
ImplicationOfSpecInline == Spec => ([]Small /\ Live)
ImplicationOfSpecTwice == Spec => (Spec => Live)
ImplicationOfOther == OtherSpec => []Small
ImplicationInPart == Live /\ (Spec => []Small)
ImplicationOfParameter(p) == p => []Small
ImplicationThroughParameter == ImplicationOfParameter(Spec)
ImplicationThroughName == LET whole == Spec IN whole => []Small
WholeSpec == Spec

LiveAndMore == Live /\ []Small
THEOREM Checked == Spec => []Small
THEOREM CheckedMore == Spec => ([]Small /\ Live)
THEOREM NotChecked == OtherSpec => []Small
THEOREM NoImplication == []Small
THEOREM CheckedByName == ImplicationOfSpec
THEOREM CheckedLabel == sixth:: (Spec => []Small)
LEMMA CheckedLemma == Spec => Live
COROLLARY CheckedLet == LET five == 5 IN Spec => [](x < five)
THEOREM CheckedProve == ASSUME NEW n \in Nat PROVE Spec => []Small
THEOREM CheckedTheorem == Spec => Checked
TheoremInPart == Checked /\ Live
TheoremInAll == \A n \in 1..2 : Checked
AXIOM Axiomatic == 1 = 1
AssumptionInPart == Axiomatic /\ []Small
SubexpressionPart == Mixed!2 /\ Mixed!1!2
=============================================================================
