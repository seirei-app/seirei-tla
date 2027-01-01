---------------------------- MODULE EnabledGuards ----------------------------
(* ENABLED as a guard, in values and under a prime. What ENABLED binds is   *)
(* gone after it, so the action around it starts without those values.      *)
EXTENDS Integers

VARIABLES x, y
vars == <<x, y>>

Init == x \in 0..2 /\ y = 0

Up == x < 2 /\ x' = x + 1 /\ UNCHANGED y
Down == x > 0 /\ x' = x - 1 /\ UNCHANGED y
CanMove(A) == ENABLED A
Limit(n) == x' \in 0..n /\ x' > x
Can[n \in 0..3] == ENABLED Limit(n)

Guard == ENABLED Up /\ x' = 0 /\ UNCHANGED y
GuardAngle == ENABLED <<Up>>_vars /\ x' = 0 /\ UNCHANGED y
NotEnabled == ~ENABLED Up /\ x' = 0 /\ UNCHANGED y
After == x' = 0 /\ ENABLED Down /\ UNCHANGED y
Last == UNCHANGED <<x, y>> /\ ENABLED Down /\ ~ENABLED Up
Primed == Up /\ (ENABLED Up)'
PrimedNot == Up /\ ~(ENABLED Up)'
PrimedLater == x' \in 0..2 /\ y' = 0 /\ (ENABLED Down)' = ENABLED Up
Parameter == CanMove(Up) /\ CanMove(Down) /\ x' = 2 /\ UNCHANGED y
ParameterPrimed == x' \in 0..2 /\ y' = 0 /\ CanMove(Down)' /\ ~CanMove(x = 1)'
Value == x' = (IF ENABLED Down THEN x - 1 ELSE 2) /\ UNCHANGED y
Exists == \E n \in 0..3 : ENABLED Limit(n) /\ x' \in {0, 1} /\ UNCHANGED y
Function == \E n \in 0..2 : Can[n] /\ x' = n /\ UNCHANGED y
SetOf == x' \in {n \in 0..2 : ENABLED Limit(n)} /\ UNCHANGED y
Let == LET can == ENABLED Up IN can /\ x' \in 0..2 /\ y' = 0 /\ can'
LetAction == LET a == x' = x + 1 IN ENABLED (a /\ x' = 2) /\ a /\ UNCHANGED y
Nested == ENABLED (Up /\ (ENABLED Up)') /\ x' = 0 /\ UNCHANGED y
NestedNext == ENABLED (Up /\ ~(ENABLED Up)') /\ x' = 0 /\ UNCHANGED y
Box == [ENABLED Up /\ x' = 0]_x /\ UNCHANGED y
Unchanged == x' \in 0..2 /\ y' = 0 /\ UNCHANGED (ENABLED Up)

Next == \/ Guard \/ GuardAngle \/ NotEnabled \/ After \/ Last \/ Primed \/ PrimedNot \/ PrimedLater
        \/ Parameter \/ ParameterPrimed \/ Value \/ Exists \/ Function \/ SetOf \/ Let \/ LetAction
        \/ Nested \/ NestedNext \/ Box \/ Unchanged
==============================================================================
