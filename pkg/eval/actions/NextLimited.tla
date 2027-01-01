----------------------------- MODULE NextLimited -----------------------------
(* The recorder explores only as many states as its limit says.             *)
EXTENDS Integers

VARIABLE x

Init == x \in 0..1
Next == \/ x < 30 /\ x' \in {x + 2, x + 1}
        \/ x > 20 /\ x' = 0
==============================================================================
