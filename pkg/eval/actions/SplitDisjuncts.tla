--------------------------- MODULE SplitDisjuncts ----------------------------
(* How Next splits into actions at its disjunctions and quantifiers, and    *)
(* what name and place each action has.                                     *)
EXTENDS Integers

CONSTANTS S, None
VARIABLES x, y

Init == x = 0 /\ y = 0

To(a, b) == x' = a /\ y' = b
One == To(1, 0)
Two == To(0, 1) \/ To(1, 1)
Three == One \/ Two
Alias == Three
List == \/ To(0, 0)
        \/ x = 0 /\ (To(1, 0) \/ To(1, 1))
Never == FALSE
Let == LET a == 1
           B == To(a, a) IN B \/ To(a, 0)
LetSet == LET T == 0..1 IN \E i \in T : x' = i /\ y' = 0
Label == here :: To(1, 1) \/ To(0, 0)
Condition == IF x = 0 THEN One ELSE Two
Each == \E i \in S : x' = i /\ y' = 0
EachNested == \E i \in S : \E j \in 0..i : x' = i /\ y' = j
EachPair == \E i \in S, j \in {1, 0} : x' = i /\ y' = j
EachState == \E i \in {x} : x' = i /\ y' = 0
EachMixed == \E i \in S : (x' = i /\ y' = 0) \/ \E j \in {y} : x' = i /\ y' = j
EachEmpty == \E i \in None : x' = i /\ y' = 0
EachEmptyInner == \E i \in S : \E j \in 1..i : x' = i /\ y' = j
EachPattern == \E <<i, j>> \in S \X S : x' = i /\ y' = j
EachFiltered == \E i \in {n \in 0..3 : n \in S} : x' = i /\ y' = 0

Next ==
  \/ One
  \/ Two
  \/ Alias
  \/ List
  \/ Never
  \/ Let
  \/ LetSet
  \/ Label
  \/ Condition
  \/ Each
  \/ EachNested
  \/ EachPair
  \/ EachState
  \/ EachMixed
  \/ EachEmpty
  \/ EachEmptyInner
  \/ EachPattern
  \/ EachFiltered
  \/ x' = 1 /\ y' = 1
  \/ (x' = 0 /\ y' = 0) \/ (x = 1 /\ One)
  \/ \E i \in S : x' = i /\ y' = i
  \/ UNCHANGED <<x, y>>
  \/ TRUE /\ One
  \/ FALSE
==============================================================================
