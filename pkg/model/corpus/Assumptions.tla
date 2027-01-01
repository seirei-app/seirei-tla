----------------------------- MODULE Assumptions -----------------------------
(* The configurations give values to First, Second and the others, and so choose what each ASSUME does. *)
EXTENDS AssumptionsLower, AssumptionsOther
CONSTANTS First, Second
Copy == INSTANCE AssumptionsCopied
LOCAL INSTANCE AssumptionsCopiedToo
ASSUME First
ASSUMPTION Second
ASSUME Named == Second /\ First
AXIOM Evident == 1 = 2
AXIOM First
ASSUME /\ First
       /\ Second
ASSUME LET both == First IN both
ASSUME Labeled == inside:: First
Broken == 1 = "a"
Undefined == CHOOSE n \in {1} : n = 2
Endless == endless[0]
Text == "text"
SetOfOne == {1}
Is(a) == a
=============================================================================
