---- MODULE Registers ----
\* Registers that one place writes and others read. Printing a trace evaluates `Init` and `Next` again, so they
\* write again.
EXTENDS Integers, TLC
VARIABLE x

Bump(i) == TLCSet(i, TLCGet(i) + 1)
InAssume == TLCSet(1, 100) /\ TLCSet(2, 0) /\ TLCSet(3, 0)
ASSUME InAssume
ASSUME PrintT(<<"assume", TLCGet(1)>>)

Init == x \in {0, 1} /\ Bump(2) /\ PrintT(<<"init", x, TLCGet(1), TLCGet(2)>>)
InitSets == x \in {0, 1} /\ TLCSet(4, x) /\ PrintT(<<"init", x, TLCGet(4)>>)
Next == x < 4 /\ x' = x + 1 /\ Bump(3) /\ PrintT(<<"next", x, TLCGet(1), TLCGet(2), TLCGet(3)>>)
NextReads == x < 4 /\ x' = x + 1 /\ PrintT(<<"next", x, TLCGet(4)>>) /\ TLCSet(4, 10 * x)
NextCounts == x < 4 /\ x' = x + 1 + (TLCGet(3) % 1) /\ Bump(3)
NextUnset == x < 4 /\ x' = x + 1 /\ TLCGet(9) = 1
Counts == PrintT(<<"invariant", x, TLCGet(2), TLCGet(3)>>)
Wrong == x # 3
WrongEarly == x # 2
WrongByCount == TLCGet(3) < 3
Post == PrintT(<<"postcondition", TLCGet(1), TLCGet(2), TLCGet(3), TLCGet("all")>>)
Shown == [x |-> x, two |-> TLCGet(2), three |-> TLCGet(3)]
====
