------------------------ MODULE SplitSelections ------------------------
(* Actions that are a part of another definition. A selected part is one     *)
(* action at the place of its path, and a part with arguments goes through   *)
(* an operator that SANY calls LAMBDA.                                       *)
EXTENDS Naturals
VARIABLES x, y
To(i, j) == x' = i /\ y' = j
Parts == /\ x = 0
         /\ second :: (To(1, 0) \/ To(0, 1))
Scaled(n) == \E i \in 0..1 : inner(i) :: To(i, n)
Two == To(1, 2) \/ To(2, 1)
Init == x = 0 /\ y = 0
A == To(1, 1)!:
B == Parts!second
C == Parts!second \/ To(3, 3)
D == Scaled(1)!inner(1)
E == Scaled(1)!(0)
F == Two!1
G == Two!:
H == Two!2 \/ Two!1
K == \E k \in 1..2 : Scaled(k)!(0)
L == To(x, 1)!:
M == LET P == To(4, 4) \/ To(5, 5) IN P!1
N == Scaled(y)!(0)
Next == A \/ B \/ C \/ D \/ E \/ F \/ G \/ H \/ K \/ L \/ N \/ Parts!second \/ Two!1
====
