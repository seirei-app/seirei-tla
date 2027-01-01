---------------------------- MODULE NextUnchanged ----------------------------
(* UNCHANGED gives variables their old values when TLC finds them behind    *)
(* tuples, definitions and arguments. It compares any other expression.     *)
EXTENDS Integers

CONSTANT N
VARIABLES x, y, z

Init == x = 0 /\ y = 0 /\ z \in 0..1

Vars == <<x, y>>
All == <<Vars, z>>
AliasOfX == x
Same(v) == UNCHANGED v
SameThree(u, v, w) == UNCHANGED <<u, <<v, w>>>>
Sum == x + y

One == x' = 1 /\ UNCHANGED y /\ UNCHANGED z
First == UNCHANGED y /\ z' = 0 /\ x' = y'
Tuple == UNCHANGED <<x, y>> /\ z' = 1 - z
Nested == UNCHANGED <<x, <<y, <<z>>>>>>
Defined == UNCHANGED Vars /\ z' = 0
DefinedTwice == UNCHANGED All
Alias == UNCHANGED AliasOfX /\ y' = 1 /\ z' = 1
Argument == Same(x) /\ Same(<<y, z>>)
ArgumentDefined == Same(Vars) /\ z' = 1
Arguments == SameThree(x, AliasOfX, y) /\ z' = 0
Let == LET v == x
           w == <<v, y>> IN UNCHANGED w /\ z' = 1
Empty == UNCHANGED <<>> /\ Nested
Constant == UNCHANGED N /\ UNCHANGED 7 /\ Nested
Expression == x' \in 0..1 /\ y' \in 0..1 /\ UNCHANGED (x + y) /\ z' = z
ExpressionDefined == x' \in 0..1 /\ y' \in 0..1 /\ UNCHANGED Sum /\ UNCHANGED z
ExpressionInTuple == x' \in 0..1 /\ y' \in 0..1 /\ UNCHANGED <<z, x - y>>
Predicate == x' \in 0..2 /\ UNCHANGED (x = 1) /\ UNCHANGED <<y, z>>
AfterChange == x' = 1 /\ UNCHANGED x /\ UNCHANGED <<y, z>>
AfterChangeInTuple == y' = 1 - y /\ UNCHANGED All
AfterAll == x' \in 0..1 /\ y' = y /\ z' = z /\ UNCHANGED <<x, y, z>>
Twice == UNCHANGED <<x, y, x, z, y, x>>
Negated == x' \in 0..1 /\ ~UNCHANGED x /\ UNCHANGED <<y, z>>
InCondition == x' \in 0..1 /\ (IF UNCHANGED x THEN y' = 0 ELSE y' = 1) /\ UNCHANGED z

Next == \/ One \/ First \/ Tuple \/ Nested \/ Defined \/ DefinedTwice \/ Alias \/ Argument \/ ArgumentDefined
        \/ Arguments \/ Let \/ Empty \/ Constant \/ Expression \/ ExpressionDefined \/ ExpressionInTuple
        \/ Predicate \/ AfterChange \/ AfterChangeInTuple \/ AfterAll \/ Twice \/ Negated \/ InCondition
==============================================================================
