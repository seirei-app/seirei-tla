--------------------------- MODULE EnabledBranches ---------------------------
(* ENABLED of actions with disjunctions, quantifiers, conditions, functions *)
(* and operators.                                                           *)
EXTENDS Integers

VARIABLES x, y, question, result
vars == <<x, y>>

Init == x \in 0..1 /\ y = 0 /\ question = 0 /\ result = FALSE

(* One action for each question, and only in the first states. *)
Ask(number, answer) == question = 0 /\ question' = number /\ result' = answer /\ UNCHANGED vars

Move[i \in 0..3] == x' = i /\ y' = i
Test[i \in 0..3] == i > 2
Changed == [i \in Nat |-> i = 2 \/ x' = i]
RECURSIVE Up(_)
Up(n) == IF n > 3 THEN FALSE ELSE (n > 1 /\ x' = n) \/ Up(n + 1)
Apply(F(_), a) == F(a)
Join(Op(_, _), a, b) == Op(a, b)
Both(p, q) == p /\ q
THEOREM Named == x = 1 /\ x' = 0

EOr == x' = 1 \/ x' = 2
EOrSecond == (x' = 1 \/ x' = 2) /\ x' = x + 2
EOrList == /\ \/ x' = 1
              \/ x' = 2
           /\ x' > 1
EOrNone == (x' = 1 \/ x' = 2) /\ x' = x - 1
EExists == \E i \in 0..3 : i > 2 /\ x' = i
EExistsNone == \E i \in 0..3 : i > 3 /\ x' = i
EExistsEmpty == \E i \in {} : x' = i
EExistsLater == (\E i, j \in 0..2 : x' = i /\ y' = j) /\ x' + y' = x + 3
EExistsPattern == \E <<i, j>> \in {<<0, 1>>, <<1, 0>>} : x' = i /\ y' = j /\ i = x
EExistsPrimed == x' \in 1..2 /\ \E i \in {x'} : i = 2
EForall == \A i \in 1..3 : IF i = 1 THEN x' \in 0..3 ELSE x' >= i
EForallNone == \A i \in 1..3 : x' = i
EForallEmpty == \A i \in {} : FALSE
EForallOne == \A i \in {2} : x' = i
EForallThen == (\A i \in {} : FALSE) /\ x = 1
EIf == IF x = 0 THEN x' = 1 ELSE FALSE
EIfPrimed == x' \in 0..1 /\ IF x' = 0 THEN FALSE ELSE y' = 1
ECase == CASE x = 0 -> FALSE [] x < 2 -> x' = 1
ECaseFirst == CASE x < 2 -> x = 0 [] TRUE -> x' = 1
ECaseOther == CASE x = 0 -> x' = 1 [] OTHER -> FALSE
EImplies == (x = 1 => FALSE) /\ x' = 0
EImpliesAction == x = 1 => x' = 0
EFunction == Move[2]
EFunctionThen == Move[2] /\ y' = x + 1
EFunctionTest == Test[3] /\ ~Test[2]
EFunctionFalse == Test[x]
EFunctionChanged == [Changed EXCEPT ![2] = FALSE][2]
EFunctionUnchanged == [Changed EXCEPT ![2] = FALSE][1] /\ x' # x
EFunctionTuple == <<x = 1, TRUE>>[1]
ERecursive == Up(0) /\ x' = 3
EOperator == Apply(LAMBDA a : x' = a /\ a = x, 1)
EArguments == Both(x' = 1, x = 0)
EBuiltInOr == Join(\/, x' = 1 /\ x = 1, FALSE)
EBuiltInMember == Join(\in, x', {1, 2}) /\ Join(=, x', x + 2)
ETheorem == Named
EPath == EIf!1 /\ x' = 1
ELabel == here :: x' = x
ETests == ~(x = 0) /\ (x = 1 <=> TRUE) /\ x # 0 /\ x' = 0
EBooleans == x = 1 /\ x' = 1 /\ (x' = 1 <=> x = 1)

Next ==
  \/ Ask(1, ENABLED EOr)
  \/ Ask(2, ENABLED EOrSecond)
  \/ Ask(3, ENABLED EOrList)
  \/ Ask(4, ENABLED EOrNone)
  \/ Ask(5, ENABLED EExists)
  \/ Ask(6, ENABLED EExistsNone)
  \/ Ask(7, ENABLED EExistsEmpty)
  \/ Ask(8, ENABLED EExistsLater)
  \/ Ask(9, ENABLED EExistsPattern)
  \/ Ask(10, ENABLED EExistsPrimed)
  \/ Ask(11, ENABLED EForall)
  \/ Ask(12, ENABLED EForallNone)
  \/ Ask(13, ENABLED EForallEmpty)
  \/ Ask(14, ENABLED EForallOne)
  \/ Ask(15, ENABLED EForallThen)
  \/ Ask(16, ENABLED EIf)
  \/ Ask(17, ENABLED EIfPrimed)
  \/ Ask(18, ENABLED ECase)
  \/ Ask(19, ENABLED ECaseFirst)
  \/ Ask(20, ENABLED ECaseOther)
  \/ Ask(21, ENABLED EImplies)
  \/ Ask(22, ENABLED EImpliesAction)
  \/ Ask(23, ENABLED EFunction)
  \/ Ask(24, ENABLED EFunctionThen)
  \/ Ask(25, ENABLED EFunctionTest)
  \/ Ask(26, ENABLED EFunctionFalse)
  \/ Ask(27, ENABLED EFunctionChanged)
  \/ Ask(28, ENABLED EFunctionUnchanged)
  \/ Ask(29, ENABLED EFunctionTuple)
  \/ Ask(30, ENABLED ERecursive)
  \/ Ask(31, ENABLED EOperator)
  \/ Ask(32, ENABLED EArguments)
  \/ Ask(33, ENABLED EBuiltInOr)
  \/ Ask(34, ENABLED EBuiltInMember)
  \/ Ask(35, ENABLED ETheorem)
  \/ Ask(36, ENABLED EPath)
  \/ Ask(37, ENABLED ELabel)
  \/ Ask(38, ENABLED ETests)
  \/ Ask(39, ENABLED EBooleans)
==============================================================================
