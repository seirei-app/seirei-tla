------------------------------ MODULE NextBoxes ------------------------------
(* [A]_v generates the states of A, and then the one where v is             *)
(* unchanged. <<A>>_v drops the states where v is unchanged.                *)
EXTENDS Integers

VARIABLES x, y
vars == <<x, y>>

Init == x = 0 /\ y = 0

Step == x' \in 0..1 /\ y' = 1
OnlyX == x' \in 0..1

Box == [Step]_vars
BoxOne == [OnlyX]_x /\ y' = 0
BoxLast == y' = 1 /\ [OnlyX]_x
BoxFalse == [FALSE]_vars
BoxExpression == y' = 1 /\ x' \in 0..1 /\ [x' = 0]_(x + y)
BoxTwice == [[Step]_vars]_vars
BoxTest == Step /\ [x' = 1]_vars
Angle == <<Step>>_vars
AngleOne == <<OnlyX>>_x /\ UNCHANGED y
AngleLast == UNCHANGED y /\ <<OnlyX>>_x
AngleExpression == <<Step>>_(x + y)
AngleOr == <<Step \/ (UNCHANGED vars)>>_x
AngleTest == Step /\ <<TRUE>>_x
AngleInBox == [<<Step>>_y]_vars
BoxInAngle == <<[Step]_vars>>_vars
AngleConstant == <<Step>>_(7)
Exists == \E i \in 0..1 : [x' = i /\ y' = i]_vars

Next == \/ Box \/ BoxOne \/ BoxLast \/ BoxFalse \/ BoxExpression \/ BoxTwice \/ BoxTest
        \/ Angle \/ AngleOne \/ AngleLast \/ AngleExpression \/ AngleOr \/ AngleTest
        \/ AngleInBox \/ BoxInAngle \/ AngleConstant \/ Exists
        \/ [x' = 1 - x /\ UNCHANGED y]_vars
==============================================================================
