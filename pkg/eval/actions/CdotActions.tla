----------------------------- MODULE CdotActions -----------------------------
(* Composed actions in many places, in models where TLC follows the         *)
(* semantics of \cdot.                                                      *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* the same without \cdot, worked out by hand.                              *)
EXTENDS Integers

VARIABLES x, y

Init == x \in 0..1 /\ y = 0

Up == x' = x + 1 /\ UNCHANGED y
Double == x' = 2 * x /\ y' = y
Swap == x' = y /\ y' = x
Then(A, B) == A \cdot B

Small == x < 2 /\ y < 2
I == INSTANCE CdotTarget WITH u <- x, v <- y

Plain == Small /\ (Up \cdot Double)
PlainMeans == Small /\ x' = 2 * x + 2 /\ y' = y
SwapTwice == Swap \cdot Swap
SwapTwiceMeans == UNCHANGED <<x, y>>
Nested == x = 0 /\ (Up \cdot (Up \cdot Double))
NestedMeans == x = 0 /\ x' = 4 /\ y' = y
NestedBoth == x = 0 /\ ((Up \cdot Up) \cdot (Swap \cdot Swap))
NestedBothMeans == x = 0 /\ x' = 2 /\ y' = y
Several == (x' \in {0, 1} /\ y' = y) \cdot (x' = x /\ y' \in 0..x)
SeveralMeans == x' \in {0, 1} /\ y' \in 0..x'
Silent == (x' = 1) \cdot (y' = x /\ x' = 0)
SilentMeans == x' = 0 /\ y' = 1
SilentFirst == (x = 1) \cdot (x' = 0 /\ y' = 0)
SilentFirstMeans == x = 1 /\ x' = 0 /\ y' = 0
Nothing == FALSE \cdot Up
NothingMeans == FALSE /\ Up
NothingLast == Up \cdot (FALSE /\ Up)
NothingLastMeans == FALSE /\ Up
Conditions == (x = 0 /\ Up) \cdot (x = 1 /\ Swap)
ConditionsMeans == x = 0 /\ x' = y /\ y' = 1
ConditionsNever == (x = 0 /\ Up) \cdot (x = 0 /\ Swap)
ConditionsNeverMeans == FALSE /\ Swap
Choices == Small /\ ((Up \/ Swap) \cdot (Double \/ Swap))
ChoicesMeans == /\ Small
                /\ \/ x' = 2 * x + 2 /\ y' = y
                   \/ x' = y /\ y' = x + 1
                   \/ x' = 2 * y /\ y' = x
                   \/ x' = x /\ y' = y
Operator == Small /\ Then(Up, Double)
OperatorMeans == Small /\ x' = 2 * x + 2 /\ y' = y
Let == LET a == x' = 3 /\ y' = 3 IN a \cdot (x = 3 /\ x' = y - 3 /\ y' = 0)
LetMeans == x' = 0 /\ y' = 0
If == Small /\ IF x = 0 THEN Up \cdot Up ELSE Up \cdot Swap
IfMeans == Small /\ IF x = 0 THEN x' = 2 /\ y' = y ELSE x' = y /\ y' = x + 1
Exists == x = 0 /\ \E i \in 1..2 : (x' = i /\ y' = y) \cdot (x' = x + i /\ y' = y)
ExistsMeans == x = 0 /\ x' \in {2, 4} /\ y' = y
Conjuncts == y' = 1 /\ ((x' = 1) \cdot (x' = x + 1))
ConjunctsMeans == x' = 2 /\ y' = 1
ConjunctsUnchanged == Small /\ UNCHANGED y /\ (Up \cdot Up)
ConjunctsUnchangedMeans == Small /\ x' = x + 2 /\ y' = y
ConjunctsAfter == ((x' = 1) \cdot (x' = x + 1)) /\ UNCHANGED y
ConjunctsAfterMeans == x' = 2 /\ y' = y
Test == x' \in 0..3 /\ y' = y /\ (Up \cdot Up)
TestMeans == x < 2 /\ x' = x + 2 /\ y' = y
TestTwo == Swap /\ (Up \cdot Swap)
TestTwoMeans == FALSE /\ Swap
Negated == x' \in 0..3 /\ y' = y /\ ~(Up \cdot Up)
NegatedMeans == x' \in 0..3 /\ x' # x + 2 /\ y' = y
Box == x = 0 /\ [Up \cdot Up]_<<x, y>>
BoxMeans == x = 0 /\ x' \in {0, 2} /\ y' = y
Instance == Small /\ I!Composed
InstanceMeans == Small /\ x' = y /\ y' = x + 1
EnabledFirst == ((ENABLED (x = 0 /\ x' = 1)) /\ Up) \cdot Up
EnabledFirstMeans == x = 0 /\ x' = 2 /\ y' = y
EnabledSecond == Up \cdot ((ENABLED (x = 1 /\ x' = 1)) /\ Up)
EnabledSecondMeans == x = 0 /\ x' = 2 /\ y' = y

Next ==
  \/ Plain \/ PlainMeans
  \/ SwapTwice \/ SwapTwiceMeans
  \/ Nested \/ NestedMeans
  \/ NestedBoth \/ NestedBothMeans
  \/ Several \/ SeveralMeans
  \/ Silent \/ SilentMeans
  \/ SilentFirst \/ SilentFirstMeans
  \/ Nothing \/ NothingMeans
  \/ NothingLast \/ NothingLastMeans
  \/ Conditions \/ ConditionsMeans
  \/ ConditionsNever \/ ConditionsNeverMeans
  \/ Choices \/ ChoicesMeans
  \/ Operator \/ OperatorMeans
  \/ Let \/ LetMeans
  \/ If \/ IfMeans
  \/ Exists \/ ExistsMeans
  \/ Conjuncts \/ ConjunctsMeans
  \/ ConjunctsUnchanged \/ ConjunctsUnchangedMeans
  \/ ConjunctsAfter \/ ConjunctsAfterMeans
  \/ Test \/ TestMeans
  \/ TestTwo \/ TestTwoMeans
  \/ Negated \/ NegatedMeans
  \/ Box \/ BoxMeans
  \/ Instance \/ InstanceMeans
  \/ EnabledFirst \/ EnabledFirstMeans
  \/ EnabledSecond \/ EnabledSecondMeans
==============================================================================
