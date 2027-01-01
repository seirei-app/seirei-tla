----------------------------- MODULE NamesAlone -----------------------------
(* The same without the hidden modules. The command of TLC loads them itself, unless it runs with
   -noGenerateSpecTE. *)
EXTENDS Naturals
CONSTANT C
VARIABLE x
Spec == x = 0 /\ [][x' = x]_x
Head == 7 + 0
Any == x = 0
Show == \A shown \in {<<1, C>>, <<2, Head>>} : [](x # shown)
=============================================================================
