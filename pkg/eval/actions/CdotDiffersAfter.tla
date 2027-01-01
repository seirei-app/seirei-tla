-------------------------- MODULE CdotDiffersAfter ---------------------------
(* Conjuncts after A \cdot B. TLC evaluates them twice: from the current    *)
(* state to the state between A and B, and from there to the next state. In *)
(* TLA+ they are only about the current and the next state.                 *)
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

(* TLC asks x' = 2 of the state between, where x is 1. *)
Primed == x = 0 /\ (Up \cdot Up) /\ x' = 2
PrimedMeans == x = 0 /\ x' = 2 /\ y' = y

(* TLC asks x = 0 of the state between, where x is 1. *)
Current == (Up \cdot Up) /\ x = 0
CurrentMeans == x = 0 /\ x' = 2 /\ y' = y

(* TLC has y' = y + 1 for both steps, so it adds 2 to y. *)
Assigned == x = 0 /\ y = 0 /\ ((x' = 1) \cdot (x' = 0)) /\ y' = y + 1
AssignedMeans == x = 0 /\ y = 0 /\ x' = 0 /\ y' = 1

(* Both steps of Swap change x and y, so TLC takes them. Together they change *)
(* nothing, so <<Swap \cdot Swap>>_<<x, y>> has no next state in TLA+.       *)
Angle == x = 2 /\ <<Swap \cdot Swap>>_<<x, y>>
AngleMeans == x = 2 /\ FALSE /\ Swap

Next ==
  \/ Primed \/ PrimedMeans
  \/ Current \/ CurrentMeans
  \/ Assigned \/ AssignedMeans
  \/ Angle \/ AngleMeans
==============================================================================
