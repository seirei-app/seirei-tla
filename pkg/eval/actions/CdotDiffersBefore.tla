-------------------------- MODULE CdotDiffersBefore --------------------------
(* A variable that has its next value before A \cdot B. TLC starts the      *)
(* state between A and B with the old value of that variable. In TLA+ the   *)
(* two values have nothing to do with each other.                           *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* without \cdot what the first one means in TLA+. The comment says why TLC *)
(* generates something else. The recorded states show both.                 *)
EXTENDS Integers

VARIABLES x, y

Init == x = 0 /\ y = 0

Up == x' = x + 1 /\ UNCHANGED y
Double == x' = 2 * x /\ y' = y
Swap == x' = y /\ y' = x
Then(A, B) == A \cdot B

(* TLC starts the state between with x = 0, and then x' = x + 1 is false. *)
Given == x = 0 /\ x' = 2 /\ (Up \cdot Up)
GivenMeans == x = 0 /\ x' = 2 /\ y' = y

(* TLC lets x be 0 between the steps, so x = 1 is false. *)
Member == x = 0 /\ x' \in 0..3 /\ ((x' \in 0..1 /\ y' = y) \cdot (x = 1 /\ x' = 3 /\ y' = y))
MemberMeans == x = 0 /\ x' = 3 /\ y' = y

Next ==
  \/ Given \/ GivenMeans
  \/ Member \/ MemberMeans
==============================================================================
