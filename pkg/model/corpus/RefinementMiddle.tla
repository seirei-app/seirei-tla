-------------------------- MODULE RefinementMiddle --------------------------
(* A module between both, so a formula goes through two substitutions. *)
EXTENDS Naturals
CONSTANT Size
VARIABLE count
Inner == INSTANCE RefinementTarget WITH value <- count, Limit <- Size
InnerAsked(n) == INSTANCE RefinementTarget WITH value <- count, Limit <- n
Spec == Inner!Spec
Both == Inner!Spec /\ Inner!Live
Asked == InnerAsked(Size)!Spec
AskedAll == \A n \in 3..Size : InnerAsked(n)!Spec
THEOREM Through == Inner!Spec => Inner!Always
=============================================================================
