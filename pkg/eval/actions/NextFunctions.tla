----------------------------- MODULE NextFunctions ----------------------------
(* A function can hold an action. TLC takes the body of a function that it    *)
(* has not built, and only asks any other function for TRUE or FALSE.         *)
EXTENDS Integers

VARIABLES x, y

Init == x \in 0..1 /\ y = 0

Move[i \in 0..2] == x' = i /\ y' = 0
Far == [i \in Nat |-> i = 2 \/ (x' = i /\ y' = 0)]
MoveTwo[i \in 0..1, j \in 0..1] == x' = i /\ y' = j
MovePattern[<<i, j>> \in {<<0, 1>>, <<1, 1>>}] == x' = i /\ y' = j
Test[i \in 0..2] == i > 0
TestState[i \in 0..2] == i > x
Constant == [i \in 0..2 |-> i = 1]
Tuple == <<TRUE, FALSE>>
Record == [yes |-> TRUE, no |-> FALSE]
Nested[i \in 0..1] == [j \in 0..1 |-> x' = i /\ y' = j]
Choice(i) == [k \in 0..1 |-> x' = k /\ y' = i]
RECURSIVE Steps(_)
Steps(n) == [k \in 0..2 |-> IF k = 0 THEN x' = n /\ y' = n ELSE Steps(n)[k - 1]]

Apply == Move[1]
ApplyAll == \E i \in 0..2 : Move[i]
ApplyTwo == x < 2 /\ MoveTwo[x, 1]
ApplyPair == \E p \in {<<0, 0>>, <<1, 0>>} : MoveTwo[p]
ApplyPattern == x < 2 /\ MovePattern[<<x, 1>>]
ApplyNested == Nested[1][0]
ApplyState == [i \in {x} |-> y' = i /\ x' = 0][x]
ApplyPrimed == x' = 1 /\ [i \in 0..1 |-> y' = i][x']
ApplyExcept == [Far EXCEPT ![2] = FALSE][1]
ApplyReplaced == [Far EXCEPT ![2] = TRUE][2] /\ x' = 1 /\ y' = 1
ApplyReplacedFalse == [Far EXCEPT ![2] = FALSE][2] /\ x' = 1 /\ y' = 1
ApplyOperator == x < 2 /\ Choice(1)[x]
ApplyRecursive == Steps(1)[2]
ApplyLet == LET A[i \in 0..1] == x' = i /\ y' = i IN A[0] \/ A[1]
Tests == \E i \in 0..2 : Test[i] /\ Constant[i] /\ x' = i /\ y' = 0
TestsState == \E i \in 0..2 : TestState[i] /\ x' = i /\ y' = 0
TestsTuple == \E i \in 1..2 : Tuple[i] /\ x' = i /\ y' = 0
TestsRecord == (Record.no \/ Record["yes"]) /\ x' = 0 /\ y' = 1
TestsLast == x' = 0 /\ y' = 0 /\ Move[0] /\ Constant[1]
TestsLastFalse == x' = 0 /\ y' = 0 /\ Move[1]

Next == \/ Apply \/ ApplyAll \/ ApplyTwo \/ ApplyPair \/ ApplyPattern
        \/ ApplyNested \/ ApplyState \/ ApplyPrimed
        \/ ApplyExcept \/ ApplyReplaced \/ ApplyReplacedFalse \/ ApplyOperator \/ ApplyRecursive
        \/ ApplyLet \/ Tests \/ TestsState \/ TestsTuple \/ TestsRecord \/ TestsLast \/ TestsLastFalse
        \/ Move[1] \/ \E i \in 0..1 : Move[i]
===============================================================================
