--------------------------- MODULE NextDuplicates ----------------------------
(* How often the same state is generated. A disjunction generates a state   *)
(* for each part, but only while a variable has no value. After that TLC    *)
(* evaluates what is left, and generates one state.                         *)
EXTENDS Integers

VARIABLES x, y

Init == /\ x = 0 \/ x = 0
        /\ y \in {0}
        /\ x = 0 \/ y = 0

To(a, b) == x' = a /\ y' = b

SameAction == To(1, 0)
SameActionAgain == To(1, 0)
Disjuncts == x < 2 /\ (To(1, 1) \/ To(1, 1))
Sets == x' \in {1, 1} /\ y' \in {0, 1, 0}
Values == \E i \in 1..3 : i < 9 /\ To(1, 1)
ValuesState == \E i \in {x, 1, 2} : To(1, 1)
TestBefore == x' = 1 /\ (x < 9 \/ y < 9) /\ y' = 0
TestAfter == To(1, 0) /\ (x < 9 \/ y < 9)
ExistsBefore == x' = 1 /\ (\E i \in 1..3 : i > 1) /\ y' = 0
ExistsAfter == To(1, 0) /\ \E i \in 1..3 : i > 1
AssignBefore == x' = 1 /\ (x' = 1 \/ x' = 1) /\ y' = 0
AssignAfter == To(1, 0) /\ (x' = 1 \/ x' = 1)
BoxBefore == x' = x /\ [x' = x]_x /\ y' = 0
BoxAfter == x' = x /\ y' = 0 /\ [x' = x]_x
UnchangedLast == (x' = x \/ x' = x) /\ UNCHANGED y
ActionAfter == To(1, 0) /\ (To(1, 0) \/ To(1, 0) \/ To(1, 1))
LastInside == y' = 1 /\ (x' = 1 \/ (x' = 1 /\ (x = x \/ y = y)))
ForallAfter == \A i \in 1..3 : IF i = 1 THEN To(1, 1) ELSE (y' = 1 \/ x' = 1)

Next == \/ SameAction \/ SameActionAgain \/ Disjuncts \/ Sets \/ Values \/ (y = y /\ Values) \/ ValuesState
        \/ TestBefore \/ TestAfter \/ ExistsBefore \/ ExistsAfter \/ AssignBefore \/ AssignAfter
        \/ BoxBefore \/ BoxAfter \/ UnchangedLast \/ ActionAfter \/ LastInside \/ ForallAfter
==============================================================================
