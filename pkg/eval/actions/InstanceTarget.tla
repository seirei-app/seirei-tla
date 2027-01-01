--------------------------- MODULE InstanceTarget ----------------------------
(* The module that the fixtures about instances instantiate.                *)
EXTENDS Integers

CONSTANT K
VARIABLES u, v

Init == u = 0 /\ v = K
Set(a, b) == u' = a /\ v' = b
Flip == u' = 1 - u /\ UNCHANGED v
Copy == u' = v /\ v' = u
Count == v < 2 /\ v' = v + 1 /\ u' = u
Pick == \E i \in 0..K : Set(i, K)
PickState == \E i \in {u} : Set(i, K)
THEOREM Moves == u' = 1 - u /\ v' = v
THEOREM Starts == u = 0 /\ v = K
Box == [Flip]_<<u, v>>
Next == Flip \/ Count \/ Set(1, K)
==============================================================================
