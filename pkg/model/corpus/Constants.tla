----------------------------- MODULE Constants ------------------------------
(* Show turns the value of every constant into a parameter of an invariant, so the recorded bindings hold it. *)
EXTENDS Naturals

CONSTANTS N, Group, F(_), G(_, _)
VARIABLE x

Spec == x = 0 /\ [][x' = x]_x
Show == \A shown \in {<<1, N>>, <<2, Group>>, <<3, F(1)>>, <<4, F(2)>>, <<5, G(1, 2)>>} : [](x # shown)
Equal == N \in Group
Miss == F(99) = 0
=============================================================================
