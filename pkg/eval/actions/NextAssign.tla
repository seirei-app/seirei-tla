------------------------------ MODULE NextAssign ------------------------------
(* How `=`, `\in` and `\subseteq` give a variable its next value. Only the    *)
(* left side can be that primed variable, and only while it has no value.     *)
EXTENDS Integers

VARIABLES x, s
vars == <<x, s>>

Init == x = 0 /\ s = {}

Is(v, e) == v = e
IsNext(v, e) == v' = e
Among(v, S) == v \in S
AmongNext(v, S) == v' \in S
WithinNext(v, S) == v' \subseteq S
AliasOfX == x
DeepAlias == AliasOfX
NextX == x'
DeepNextX == NextX
Keep == s' = s
Even(v) == v \in 0..3 /\ v % 2 = 0

Equals == x = 0 /\ x' = 1 /\ s' = {x, x'}
Later == x = 0 /\ s' = {3} /\ x' = CHOOSE e \in s' : TRUE
SameTwice == x = 0 /\ x' = 2 /\ x' = 2 /\ Keep
OtherTwice == x = 0 /\ x' = 2 /\ x' = 3 /\ Keep
RightSide == x = 0 /\ x' = 2 /\ 2 = x' /\ Keep
RightSideOther == x = 0 /\ x' = 2 /\ 3 = x' /\ Keep
RightSideBefore == x = 0 /\ x' = 2 /\ x = x' /\ Keep
Member == x' \in {2, 0, 1, 2} /\ Keep
MemberTwice == x' \in 0..3 /\ x' \in {1, 3, 5} /\ Keep
MemberEmpty == x' \in {} /\ Keep
NotPrimed == x \in {0, 1} /\ x' = 0 /\ Keep
Subset == x' = 0 /\ s' \subseteq {1, 2}
SubsetTwice == x' = 0 /\ s' \subseteq {1, 2} /\ s' \subseteq {2, 3}
SubsetEmpty == x' = 0 /\ s' \subseteq {}
SubsetNotPrimed == x = 0 /\ s \subseteq {1, 2} /\ x' = 3 /\ Keep
InSubset == x = 0 /\ x' = 0 /\ s' \in SUBSET {1, 2}
Parameter == x = 0 /\ IsNext(x, 1) /\ AmongNext(s, {{1}, {2}})
PrimedArgument == x = 0 /\ Is(x', 2) /\ Among(s', {{1}, {}})
ParameterSubset == x = 0 /\ x' = 1 /\ WithinNext(s, {3})
PrimedTwice == x = 0 /\ Even(x') /\ Keep
PrimedAlias == x = 0 /\ DeepAlias' = 3 /\ Keep
AliasPrimed == x = 0 /\ DeepNextX = 2 /\ Keep
AliasMember == x = 0 /\ DeepNextX \in {1, 3} /\ Keep
Let == x = 0 /\ LET v == x
                    w == v' IN w = 1 /\ s' = {w, v}
LetPrimed == x = 0 /\ (LET v == x IN v)' = 2 /\ Keep
LetLeft == x = 0 /\ (LET v == x IN v') = 3 /\ Keep
LetOperator == x = 0 /\ LET Set(e) == x' = e IN Set(2) /\ Keep
Labelled == x = 0 /\ (lab :: x') = 3 /\ Keep
Filter == x = 0 /\ x' \in {i \in 0..3 : i > 1} /\ Keep
Self == x' = x /\ s' = s
Function == x = 0 /\ x' = [i \in 0..3 |-> 3 - i][x] /\ Keep

Next == \/ Equals \/ Later \/ SameTwice \/ OtherTwice \/ RightSide \/ RightSideOther \/ RightSideBefore
        \/ Member \/ MemberTwice \/ MemberEmpty \/ NotPrimed
        \/ Subset \/ SubsetTwice \/ SubsetEmpty \/ SubsetNotPrimed \/ InSubset
        \/ Parameter \/ PrimedArgument \/ ParameterSubset \/ PrimedTwice \/ PrimedAlias \/ AliasPrimed \/ AliasMember
        \/ Let \/ LetPrimed \/ LetLeft \/ LetOperator \/ Labelled \/ Filter \/ Self \/ Function
===============================================================================
