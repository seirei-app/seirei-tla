---- MODULE Exit ----
\* `TLCSet("exit", TRUE)` in each place.
EXTENDS Integers, TLC
VARIABLE x

At(v) == IF v = 2 THEN PrintT("exit") /\ TLCSet("exit", TRUE) ELSE TRUE
Never(v) == TLCSet("exit", FALSE)
Init == x = 0
InitExits == x \in 0..3 /\ At(x)
Plain == x < 6 /\ x' \in {x + 1, x + 2}
Next == (x < 6 /\ x' = x + 1 /\ At(x')) \/ (x < 6 /\ x' = x + 2)
NextNever == x < 6 /\ x' = x + 1 /\ Never(x)
Invariant == At(x)
Implied == At(x)
Property == [][At(x')]_x
Constraint == At(x)
ActionConstraint == At(x')
Wrong == x # 3
WrongTwo == x # 2
Alias == [x |-> x, exit |-> At(x)]
Post == PrintT(<<"postcondition", TLCGet("distinct")>>)
PostExits == TLCGet("distinct") > 0 /\ At(2)
====
