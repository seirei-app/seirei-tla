--------------------------- MODULE SplitParameters ---------------------------
(* An operator whose arguments are all constant gives the actions of its    *)
(* body, with its parameters. With any other argument it is one action.     *)
EXTENDS Integers

CONSTANTS m, S
VARIABLES x, y

Init == x = 0 /\ y = 0

Move(i) == x' = i /\ y' = 0
MoveTwo(i, j) == x' = i /\ y' = j
Either(i, j) == (x' = i /\ y' = 0) \/ (x' = 0 /\ y' = j)
Outer(i) == Move(i) \/ MoveTwo(i, i) \/ (x' = i /\ y' = 1)
Deeper(i, k) == \E j \in 0..k : MoveTwo(i, j)
Sets(T, k) == x' \in T /\ y' = k
Values(a, b, c, d) == x' = 1 /\ y' = 1
Apply(F(_), a) == F(a) \/ (x' = a /\ y' = 1)
Result(F(_), a) == x' = F(a) /\ y' = 0
Double(a) == a * 2
Test(p) == p \/ (x' = 1 /\ y' = 1)
Unused(a) == x' = 0 /\ y' = 0
RECURSIVE Down(_)
Down(n) == (x' = n /\ y' = 0) \/ IF n = 0 THEN FALSE ELSE Down(n - 1)
Inner == Move(1)

Next ==
  \/ Move(1)
  \/ Move(0 + 1)
  \/ Move(x)
  \/ MoveTwo(1, y)
  \/ MoveTwo(x, 0)
  \/ Either(1, 1)
  \/ Either(x, 1)
  \/ Outer(1)
  \/ Outer(x)
  \/ Inner
  \/ \E i \in S : Move(i)
  \/ \E i \in S : MoveTwo(i, x)
  \/ \E i \in S : MoveTwo(i, 1 - i)
  \/ \E i \in S : Outer(i)
  \/ \E i \in {x} : Move(i)
  \/ \E i \in S : Move(i) /\ x = 0
  \/ Deeper(1, 1)
  \/ Deeper(1, x)
  \/ Sets({0, 1}, 0)
  \/ Sets(S, 1)
  \/ Values(<<1, "text">>, [a |-> m, b |-> TRUE], [i \in {3, 5} |-> i], {m})
  \/ Values(SUBSET {1}, 1..3, m, "a\tb")
  \/ Apply(Move, 1)
  \/ Apply(LAMBDA a : MoveTwo(a, a), 1)
  \/ Result(Double, 0)
  \/ Test(x = 5)
  \/ Test(FALSE)
  \/ Unused(1 \div 0)
  \/ Unused(x)
  \/ Down(1)
  \/ LET Local(i) == x' = i /\ y' = i IN Local(1) \/ Local(x)
  \/ LET n == 1 IN Move(n)
  \/ LET n == x IN Move(n)
==============================================================================
