---------------------------- MODULE EnabledAssign ----------------------------
(* ENABLED of actions that give values with `=`, `\in` and `\subseteq`. It  *)
(* is true when the action has a next state, whether that state is complete *)
(* or not.                                                                  *)
EXTENDS Integers

VARIABLES x, y, question, result
vars == <<x, y>>

Init == x \in 0..1 /\ y = 0 /\ question = 0 /\ result = FALSE

(* One action for each question, and only in the first states. *)
Ask(number, answer) == question = 0 /\ question' = number /\ result' = answer /\ UNCHANGED vars

Is(v, e) == v = e
IsNext(v, e) == v' = e
AliasOfX == x
NextX == x'

ENothing == TRUE
ENever == FALSE
EPredicate == x = 1
EAssign == x' = 1
EAssignAll == x' = x + 1 /\ y' = x'
ESame == x' = 1 /\ x' = 1
EOther == x' = 1 /\ x' = 2
ERight == x' = 1 /\ 1 = x'
ERightOther == x' = 1 /\ 2 = x'
EGuard == x = 0 /\ x' = 1
ERead == x' = x + 1 /\ x' = 1
EMember == x' \in 0..3 /\ x' > 2
EMemberNone == x' \in 0..3 /\ x' > 3
EMemberEmpty == x' \in {}
EMemberTwice == x' \in 0..3 /\ x' \in {x + 3, 7}
EMemberState == x \in {1, 2} /\ y' = 0
ESubset == x' \subseteq {1, 2} /\ x' # {}
ESubsetNone == x' \subseteq {1, 2} /\ 3 \in x'
ESubsetTwice == x' \subseteq {1, 2} /\ x' \subseteq {2, 3} /\ x' = {2}
ESubsetState == {x} \subseteq {1, 2} /\ y' = 0
ESearch == x' \in 0..2 /\ y' \in 0..2 /\ x' + y' = 4
ESearchNone == x' \in 0..2 /\ y' \in 0..2 /\ x' + y' = 5
EParameter == IsNext(x, 2) /\ x' > x
EPrimedArgument == Is(x', 2) /\ x' < x
EAlias == AliasOfX' = 1 /\ x' = x
EAliasPrimed == NextX \in {0, 5} /\ x' > x + 4
ELet == LET v == x
            a == v' = 1 IN a /\ v = 1
ELetPrimed == LET v == x' IN x' \in 0..2 /\ v = x + 1
ELetCondition == LET p == x = 1 IN p /\ p
EExpression == x' = 1 /\ y' = 0 /\ (x + y)' = 1
EExpressionLater == x' \in 0..1 /\ y' = 0 /\ (x + y)' = x + 1

Next ==
  \/ Ask(1, ENABLED ENothing)
  \/ Ask(2, ENABLED ENever)
  \/ Ask(3, ENABLED EPredicate)
  \/ Ask(4, ENABLED EAssign)
  \/ Ask(5, ENABLED EAssignAll)
  \/ Ask(6, ENABLED ESame)
  \/ Ask(7, ENABLED EOther)
  \/ Ask(8, ENABLED ERight)
  \/ Ask(9, ENABLED ERightOther)
  \/ Ask(10, ENABLED EGuard)
  \/ Ask(11, ENABLED ERead)
  \/ Ask(12, ENABLED EMember)
  \/ Ask(13, ENABLED EMemberNone)
  \/ Ask(14, ENABLED EMemberEmpty)
  \/ Ask(15, ENABLED EMemberTwice)
  \/ Ask(16, ENABLED EMemberState)
  \/ Ask(17, ENABLED ESubset)
  \/ Ask(18, ENABLED ESubsetNone)
  \/ Ask(19, ENABLED ESubsetTwice)
  \/ Ask(20, ENABLED ESubsetState)
  \/ Ask(21, ENABLED ESearch)
  \/ Ask(22, ENABLED ESearchNone)
  \/ Ask(23, ENABLED EParameter)
  \/ Ask(24, ENABLED EPrimedArgument)
  \/ Ask(25, ENABLED EAlias)
  \/ Ask(26, ENABLED EAliasPrimed)
  \/ Ask(27, ENABLED ELet)
  \/ Ask(28, ENABLED ELetPrimed)
  \/ Ask(29, ENABLED ELetCondition)
  \/ Ask(30, ENABLED EExpression)
  \/ Ask(31, ENABLED EExpressionLater)
==============================================================================
