------------------------- MODULE CdotDiffersEnabled --------------------------
(* ENABLED of composed actions where TLC does not follow the semantics.     *)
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
Same == INSTANCE CdotTarget WITH u <- x, v <- x
Keep == UNCHANGED <<x, y>>

(* Between the actions u = 1 and v = 2. TLC has one x for both. *)
Instance == x = 0 /\ Same!CanPart /\ Keep
InstanceMeans == x = 0 /\ Keep

(* TLC starts the state between with x = 0, and then x' = x + 1 is false. *)
Given == ENABLED (x' = 2 /\ (Up \cdot Up)) /\ Keep
GivenMeans == x = 0 /\ Keep

(* TLC asks x = 0 of the state between, where x is 1. *)
Current == ENABLED ((Up \cdot Up) /\ x = 0) /\ Keep
CurrentMeans == x = 0 /\ Keep

Next ==
  \/ Instance \/ InstanceMeans
  \/ Given \/ GivenMeans
  \/ Current \/ CurrentMeans
==============================================================================
