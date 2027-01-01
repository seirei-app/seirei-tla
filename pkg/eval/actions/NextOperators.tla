----------------------------- MODULE NextOperators ----------------------------
(* Actions behind recursive operators, operators as arguments, labels, paths  *)
(* and the names of theorems.                                                 *)
EXTENDS Integers

VARIABLES x, y

Init == x = 0 /\ y = 0

To(a, b) == x' = a /\ y' = b
Keep(v) == v' = v
RECURSIVE Up(_, _)
Up(n, m) == IF n > m THEN FALSE ELSE To(n, m) \/ Up(n + 1, m)
RECURSIVE Until(_)
Until(n) == x' = n \/ (n > 0 /\ Until(n - 1))
RECURSIVE Even(_), Odd(_)
Even(n) == IF n = 0 THEN To(0, 1) ELSE Odd(n - 1)
Odd(n) == IF n = 0 THEN To(1, 0) ELSE Even(n - 1)
Twice(F(_, _), a) == F(a, 0) \/ F(a, 1)
Both(F(_), G(_)) == F(x) /\ G(y)
Pass(F(_), v) == Both(F, LAMBDA w : F(w) /\ w' = v)
Join(Op(_, _), a, b) == Op(a, b)
Inc(v) == v' = 1 - v
Condition(P, Q) == P /\ Q
Choose(P, Q) == P \/ Q
THEOREM Named == y = 0 /\ To(1, 1)
Parts == /\ x = 0
         /\ second :: To(1, 0)
Scaled(n) == \E i \in 0..1 : inner(i) :: To(i, n)

Recursive == x = 0 /\ Up(0, 1)
RecursiveVariable == x < 2 /\ Until(2) /\ Keep(y)
Mutual == \E n \in 0..3 : Even(n)
OperatorArgument == Twice(To, 1)
LambdaArgument == Twice(LAMBDA a, b : To(b, a), x % 2)
OperatorArguments == x < 2 /\ Both(Inc, Keep)
PassedOn == x < 2 /\ Pass(Inc, 1)
ActionArguments == Condition(x = 0, To(0, 1))
ActionArgumentsOr == Choose(To(1, 0), Keep(x) /\ Keep(y))
Theorem == Named /\ TRUE
Path == To(1, 1)!:
Selected == Parts!second
SelectedArgument == Condition(x = 1, Parts!1 \/ Parts!second)
SelectedLabel == Scaled(1)!inner(1)
BuiltInOr == Join(\/, To(0, 1), To(1, 1))
BuiltInAnd == Join(/\, x' \in 0..1, y' = x')
BuiltInEquals == Join(=, x', 1) /\ Join(\in, y', {0, 1})
BuiltInTest == x = 0 /\ Join(\subseteq, {x}, {0}) /\ To(1, 1)
LetRecursive == LET RECURSIVE Count(_)
                    Count(n) == IF n = 0 THEN FALSE ELSE To(n, n) \/ Count(n - 1)
                IN x = 0 /\ Count(2)

Next == \/ Recursive \/ RecursiveVariable \/ Mutual \/ OperatorArgument \/ LambdaArgument \/ OperatorArguments
        \/ PassedOn \/ ActionArguments \/ ActionArgumentsOr \/ Theorem
        \/ Path \/ Selected \/ SelectedArgument \/ SelectedLabel
        \/ BuiltInOr \/ BuiltInAnd \/ BuiltInEquals \/ BuiltInTest \/ LetRecursive
===============================================================================
