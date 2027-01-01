----------------------- MODULE InitErrorMemberInfinite -----------------------
(* A variable in a set that TLC cannot list. It can test the membership of  *)
(* a value.                                                                 *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = 2 /\ y = 2 /\ y \in Nat
        \/ x = 2 /\ y \in Nat

Next == UNCHANGED <<x, y>>
==============================================================================
