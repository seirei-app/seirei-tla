---- MODULE CountsMany ----
\* So many states that a checker has to drop the values of the earlier ones. A register keeps one of them.
EXTENDS Integers, Sequences, TLC
VARIABLES x, y
Init == x = 0 /\ y = {} /\ TLCSet(1, {})
Next == x < 40000 /\ x' = x + 1 /\ y' = {x % 7, 3, x % 5, x} /\ TLCSet(1, {"s" \o ToString(x % 9), "t"}) /\ TLCEval({5, 4}) = {4, 5}
Inv == TLCGet(1) # {"u"}
Post == PrintT(<<TLCGet(1), TLCGet("distinct")>>)
====
