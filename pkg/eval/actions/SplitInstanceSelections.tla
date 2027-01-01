-------------------- MODULE SplitInstanceSelections --------------------
(* The same through an INSTANCE and into a LET.                              *)
EXTENDS Naturals
VARIABLES x, y
I == INSTANCE SelectionsTarget WITH u <- x, v <- y
P == INSTANCE SelectionsTarget WITH u <- y, v <- x
To(i, j) == x' = i /\ y' = j
Two == To(1, 2) \/ To(2, 1)
Lets == LET P1(k) == To(k, k) Q == To(4, 4) \/ To(5, 5) IN P1(1) \/ Q
Init == x = 0 /\ y = 0
A == I!Two!1
B == I!Two!:
C == I!Some(1)!(0)
D == I!Some(1)!(0)!2
E == I!Some(x)!(0)
F == Lets!:!Q!1
G == Lets!:!P1(3)
H == Lets!:!Q
J == I!Let!:!Q
K == I!Let!:!P(2)
L == I!To(1, 1)!1 /\ y' = 0
M == F \/ (Two!1 /\ y' = 9)
O == A!1 /\ y' = 1
Q == A!: \/ A
Next == A \/ B \/ C \/ D \/ E \/ F \/ G \/ H \/ J \/ K \/ L \/ M \/ O \/ Q
====
