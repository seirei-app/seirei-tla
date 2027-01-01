---- MODULE Pick ----
EXTENDS Integers, TLC, TLCExt
(* TLC meets a null pointer where PickSuccessor looks at no complete next state, so these cases only look at steps. *)
VARIABLES x, y

Init == x = 0 /\ y = 0
Next == /\ x' \in {(x + 1) % 3, x}
        /\ y' = 0
Guarded == PickSuccessor(PrintT(<<"guard", x, x'>>))
Early == PickSuccessor(TLCGet("level") < 9)
Known == PickSuccessor(FALSE)
OnlyKnown == x = x' /\ PickSuccessor(FALSE)
Number == PickSuccessor(1)
Steps == [][PickSuccessor(FALSE)]_x
After == Next /\ PickSuccessor(TRUE)
====
