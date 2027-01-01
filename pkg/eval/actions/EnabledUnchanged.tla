-------------------------- MODULE EnabledUnchanged ---------------------------
(* ENABLED of UNCHANGED, [A]_v and <<A>>_v, and of actions that contain     *)
(* ENABLED.                                                                 *)
EXTENDS Integers

VARIABLES x, y, question, result
vars == <<x, y>>
all == <<<<y>>, vars>>

Init == x \in 0..1 /\ y = 0 /\ question = 0 /\ result = FALSE

(* One action for each question, and only in the first states. *)
Ask(number, answer) == question = 0 /\ question' = number /\ result' = answer /\ UNCHANGED vars

AliasOfX == x
Seven == 7
Step == x' = 1 - x /\ UNCHANGED y

EUnchanged == UNCHANGED x
EUnchangedAfter == x' = 1 /\ UNCHANGED x
EUnchangedBefore == UNCHANGED x /\ x' = 1
EUnchangedTuple == UNCHANGED <<x, y>> /\ x' = y'
EUnchangedNested == UNCHANGED <<y, <<x, <<y>>>>>> /\ x' = 0
EUnchangedDefined == UNCHANGED vars /\ x' = 0
EUnchangedTwice == UNCHANGED all /\ UNCHANGED vars /\ x' = 0
EUnchangedAlias == UNCHANGED AliasOfX /\ x' = 0
EUnchangedEmpty == UNCHANGED <<>> /\ x = 0
EUnchangedConstant == UNCHANGED Seven /\ x = 0
EUnchangedNumber == UNCHANGED 7 /\ x = 0
EUnchangedLet == (LET v == <<x, y>> IN UNCHANGED v) /\ x' = 0
EUnchangedSum == x' \in 0..1 /\ y' \in 0..1 /\ UNCHANGED (x + y) /\ x' = 1
EUnchangedPredicate == x' \in 0..1 /\ UNCHANGED (x = 1) /\ x' = 1
ENotUnchanged == x' = 0 /\ ~UNCHANGED x
EBox == [x' = 1]_x
EBoxThen == [x' = 1]_x /\ x' = 0
EBoxFalse == [FALSE]_vars /\ x' = 0
EBoxTest == x' = 1 /\ [x' = 0]_x
EAngle == <<x' = 1>>_x
EAngleTuple == <<x' = 1 /\ y' = 0>>_<<x, y>>
EAngleVars == <<x' \in 0..1 /\ UNCHANGED y>>_vars /\ x' = 0
EAngleUnchanged == <<UNCHANGED vars>>_vars
EAngleSum == <<x' = 1 /\ y' = 0>>_(x + y)
EAngleTest == x' = 1 /\ <<TRUE>>_x
EAngleStep == <<Step>>_vars
EInner == ENABLED (x' = 1 /\ x' = x)
EInnerThen == (ENABLED (x' = 5)) /\ x' = 1 /\ x' = x
EInnerNone == ENABLED (x' = 1 /\ x' = 2) \/ x' = 3
EInnerNot == ~ENABLED (x = 1 /\ x' = 2) /\ x' = 3
EInnerAfter == x' = 1 /\ (ENABLED (x' = 2 /\ x = 1)) /\ y' = 0
EInnerPrimed == x' = 1 /\ y' = 0 /\ (ENABLED (x = 1 /\ x' = 2))'

Next ==
  \/ Ask(1, ENABLED EUnchanged)
  \/ Ask(2, ENABLED EUnchangedAfter)
  \/ Ask(3, ENABLED EUnchangedBefore)
  \/ Ask(4, ENABLED EUnchangedTuple)
  \/ Ask(5, ENABLED EUnchangedNested)
  \/ Ask(6, ENABLED EUnchangedDefined)
  \/ Ask(7, ENABLED EUnchangedTwice)
  \/ Ask(8, ENABLED EUnchangedAlias)
  \/ Ask(9, ENABLED EUnchangedEmpty)
  \/ Ask(10, ENABLED EUnchangedConstant)
  \/ Ask(11, ENABLED EUnchangedNumber)
  \/ Ask(12, ENABLED EUnchangedLet)
  \/ Ask(13, ENABLED EUnchangedSum)
  \/ Ask(14, ENABLED EUnchangedPredicate)
  \/ Ask(15, ENABLED ENotUnchanged)
  \/ Ask(16, ENABLED EBox)
  \/ Ask(17, ENABLED EBoxThen)
  \/ Ask(18, ENABLED EBoxFalse)
  \/ Ask(19, ENABLED EBoxTest)
  \/ Ask(20, ENABLED EAngle)
  \/ Ask(21, ENABLED EAngleTuple)
  \/ Ask(22, ENABLED EAngleVars)
  \/ Ask(23, ENABLED EAngleUnchanged)
  \/ Ask(24, ENABLED EAngleSum)
  \/ Ask(25, ENABLED EAngleTest)
  \/ Ask(26, ENABLED EAngleStep)
  \/ Ask(27, ENABLED EInner)
  \/ Ask(28, ENABLED EInnerThen)
  \/ Ask(29, ENABLED EInnerNone)
  \/ Ask(30, ENABLED EInnerNot)
  \/ Ask(31, ENABLED EInnerAfter)
  \/ Ask(32, ENABLED EInnerPrimed)
==============================================================================
