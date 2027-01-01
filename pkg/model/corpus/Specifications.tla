--------------------------- MODULE Specifications ---------------------------
(* Shapes of a SPECIFICATION. Each configuration names one of them. *)
EXTENDS Naturals, TLC

CONSTANTS Yes, Group, Same(_)
VARIABLES x, y, ready

vars == <<x, y, ready>>
Init == x = 0 /\ y = 0 /\ ready = TRUE
Small == x < 5
Next == x' = (x + 1) % 3 /\ UNCHANGED <<y, ready>>
Other == y' = y /\ UNCHANGED <<x, ready>>
Add(n) == x' = (x + n) % 3 /\ UNCHANGED <<y, ready>>
Identity(a) == a
Three == 1 + 2
Broken == 1 = "a"
Live == <>(x = 1)
Box == [][Next]_vars

Plain == Init /\ [][Next]_vars
Reversed == [][Next]_vars /\ Init
Nested == (Init /\ (Small /\ y = 0)) /\ ([][Next]_vars /\ (WF_vars(Next) /\ SF_x(Next)))
Bulleted ==
  /\ Init
  /\ /\ Small
     /\ y = 0
  /\ [][Next]_vars
  /\ /\ WF_vars(Next)
     /\ Live
Inline == x = 0 /\ y = 0 /\ ready = TRUE /\ [][x' = x /\ y' = y /\ ready' = ready]_vars
ByName == Plain
ByNames == Init /\ Box
ReplacedByItself == Init /\ Small
TwoLevels == ByName /\ WF_vars(Next)
InitOnly == Init
InitOnlyInline == x = 0 /\ y = 0 /\ ready = TRUE
NextOnly == [][Next]_vars
FairOnly == WF_vars(Next)
InitTwice == Init /\ Init /\ [][Next]_vars

LetAround == LET start == Init IN start /\ [][Next]_vars
LetInside == Init /\ (LET step == Next IN [][step]_vars)
LetOperator == LET id(a) == a IN id(Init /\ [][Next]_vars)
LetInsideFairness == Init /\ [][Next]_vars /\ LET step == Next IN WF_vars(step)
LetState == (LET zero == 0 IN x = zero /\ y = zero) /\ ready = TRUE /\ [][Next]_vars

LabelInit == (first:: Init) /\ [][Next]_vars
LabelNext == Init /\ (second:: [][Next]_vars)
LabelBoth == all:: (Init /\ [][Next]_vars)
LabelFair == Init /\ [][Next]_vars /\ (third:: WF_vars(Next))
LabelAction == Init /\ [][step:: Next]_vars

With(start, step) == start /\ [][step]_vars
Parameters == With(Init, Next)
ParametersInline == With(x = 0 /\ y = 0 /\ ready = TRUE, x' = x /\ UNCHANGED <<y, ready>>)
ParameterNested == Identity(With(Identity(Init), Identity(Next)))
ParameterInPart(n) == x = n /\ y = 0 /\ ready = TRUE /\ [][Add(n)]_vars /\ WF_vars(Add(n))
ParameterValue == ParameterInPart(2)
ParameterExpression == ParameterInPart(Three + 1)
ParameterOfParameter(m) == ParameterInPart(m + 1)
ParameterTwice == ParameterOfParameter(1)
ParameterUnused(a) == Init /\ [][Next]_vars /\ WF_vars(Next)
ParameterNotUsed == ParameterUnused(5)
ParameterFormula(a, b) == a /\ b
ParameterSwapped == ParameterFormula([][Next]_vars, ParameterFormula(WF_vars(Next), Init))
Apply(Op(_), a) == Op(a)
OperatorParameter == Apply(Identity, Init) /\ [][Next]_vars
OperatorLambda == Apply(LAMBDA a : a /\ y = 0, x = 0 /\ ready = TRUE) /\ [][Next]_vars
OperatorInPart(Op(_)) == Init /\ [][Op(1)]_vars
OperatorPart == OperatorInPart(Add)
OperatorPartLambda == OperatorInPart(LAMBDA n : Add(n + 1))
FairOf(A, v) == WF_v(A)
ParameterAction == Init /\ [][Next]_vars /\ FairOf(Next, vars)
ParameterOfOperator == Init /\ [][Next]_vars /\ FairOf(Add(Three), <<x, y>>)
LetWithParameter(n) == LET start == x = n IN start /\ y = 0 /\ ready = TRUE /\ [][Next]_vars
LetParameter == LetWithParameter(1)
ConstantOperator == Same(Init) /\ [][Next]_vars
RECURSIVE Again(_)
Again(n) == IF n = 0 THEN x = 0 ELSE Again(n - 1)
Recursive == Again(2) /\ y = 0 /\ ready = TRUE /\ [][Next]_vars
Subscripted(A, v) == [][A]_v
SubscriptParameter == Init /\ Subscripted(Next, vars)

Quantified == Init /\ [][Next]_vars /\ \A n \in 1..2 : WF_vars(Add(n))
QuantifiedGroup == Init /\ [][Next]_vars /\ \A n \in Group : WF_vars(Add(1)) /\ SF_vars(Add(1))
QuantifiedExists == Init /\ [][Next]_vars /\ \E n \in 1..2 : WF_vars(Add(n))
QuantifiedEmpty == Init /\ [][Next]_vars /\ \A n \in {} : WF_vars(Add(n))
QuantifiedInit == (\A n \in 1..2 : x < n) /\ x = 0 /\ y = 0 /\ ready = TRUE /\ [][Next]_vars
QuantifiedWhole == \A n \in 1..2 : Init /\ [][Next]_vars
Strong == Init /\ [][Next]_vars /\ SF_vars(Next)
Eventually == Init /\ [][Next]_vars /\ <>(x = 1) /\ []<>(x = 1) /\ <>[](x < 5) /\ (x = 0 ~> x = 1)
Angle == Init /\ [][Next]_vars /\ []<><<Next>>_vars /\ <><<Next>>_x
Disjunction == (Init \/ Small) /\ [][Next]_vars
DisjunctionOfFairness == Init /\ [][Next]_vars /\ (WF_vars(Next) \/ SF_vars(Next))
Implication == Init /\ [][Next]_vars /\ (Small => Live)
Conditional == Init /\ [][Next]_vars /\ (IF Yes THEN WF_vars(Next) ELSE SF_vars(Next))
Negation == Init /\ [][Next]_vars /\ ~Live
Enabled == Init /\ ENABLED Next /\ [][Next]_vars
Equivalent == Init /\ [][Next]_vars /\ (Live <=> Live)
Guarantee == Init /\ [][Next]_vars /\ (Live -+-> Live)

AlwaysState == Init /\ [][Next]_vars /\ [](x < 5)
AlwaysName == Init /\ [][Next]_vars /\ []Small
AlwaysTrue == Init /\ [][Next]_vars /\ []TRUE
AlwaysTemporal == Init /\ [][Next]_vars /\ [](x = 0 => <>(x = 1))
AlwaysLive == Init /\ [][Next]_vars /\ []Live
AlwaysLabel == Init /\ [][Next]_vars /\ [](fourth:: x < 5)
AlwaysLet == Init /\ [][Next]_vars /\ [](LET five == 5 IN x < five)
AlwaysEnabled == Init /\ [][Next]_vars /\ [](ENABLED Next)
BoxOfName == Init /\ []([Next]_vars)
TwoBoxes == Init /\ [][Next]_vars /\ [][Other]_vars
TwoBoxesSame == Init /\ Box /\ Box
ActionPart == Init /\ Next
ActionWhole == Next
SquareWithoutBox == Init /\ [Next]_vars
Unchanged == Init /\ [][FALSE]_vars
Hidden == \EE z : Init /\ [][Next]_vars
HiddenPart == Init /\ [][Next]_vars /\ \EE z : <>(x = 1)
ForAllPart == Init /\ [][Next]_vars /\ \AA z : <>(x = 1)

ConstantTrue == TRUE /\ Init /\ [][Next]_vars
ConstantFalse == FALSE /\ Init /\ [][Next]_vars
ConstantDeclared == Yes /\ Init /\ [][Next]_vars
ConstantNumber == Three /\ Init /\ [][Next]_vars
ConstantInline == 1 + 1 = 2 /\ Init /\ [][Next]_vars
ConstantBroken == Broken /\ Init /\ [][Next]_vars
VariablePart == ready /\ x = 0 /\ y = 0 /\ [][Next]_vars

SubscriptMissing == Init /\ [][Next]_x
SubscriptTwoMissing == Init /\ [][Next]_<<y>>
SubscriptTuples == Init /\ [][Next]_<<x, <<y, <<ready>>>>>>
SubscriptMore == Init /\ [][Next]_<<vars, x, x + 1, "text">>
SubscriptNumber == Init /\ [][Next]_<<vars, 1>>
SubscriptOnlyNumber == Init /\ [][Next]_(1)
SubscriptRecord == Init /\ [][Next]_[a |-> vars]
SubscriptSum == Init /\ [][Next]_(x + y)
SubscriptLet == Init /\ [][Next]_(LET all == vars IN all)
SubscriptLabel == Init /\ [][Next]_(fifth:: vars)
SubscriptConditional == Init /\ [][Next]_(IF Yes THEN vars ELSE vars)
SubscriptCall == Init /\ [][Next]_(Identity(vars))
SubscriptPair(a, b) == <<a, <<b>>>>
SubscriptCallTwo == Init /\ [][Next]_(SubscriptPair(x, SubscriptPair(y, ready)))

Subexpression == Plain!1 /\ Plain!2
SubexpressionFair == Init /\ [][Next]_vars /\ Nested!2!2
SubexpressionLabel == LabelInit!first /\ [][Next]_vars

WithLive == Init /\ [][Next]_vars /\ Live
WithLiveAndFair == Init /\ [][Next]_vars /\ Live /\ WF_vars(Next)
LiveThenFair == <>(x = 2) /\ WF_vars(Next)
WithLiveConjunction == Plain /\ LiveThenFair
InlineLive == Init /\ [][Next]_vars /\ <>(x = 1)

PlainAndMore == Plain /\ Live
THEOREM Checked == Plain => []Small
WithTheorem == Checked /\ Plain
=============================================================================
