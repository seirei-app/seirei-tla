------------------------------ MODULE Sections ------------------------------
(* The names that INIT, NEXT, INVARIANT, VIEW and the other sections can list. *)
EXTENDS Naturals, TLC

CONSTANTS S, Given
VARIABLES x, y

vars == <<x, y>>
Init == x = 0 /\ y = 0
Next == x' = (x + 1) % 3 /\ y' = y
Spec == Init /\ [][Next]_vars

TypeOK == x \in 0..2
Small == x < 5
Steps == x' # x
Live == <>(x = 1)
Always == []TypeOK
WithArgument(a) == x = a
True == TRUE
False == FALSE
Three == 3
Sum == 1 + 2
Record == [a |-> 1]
Failing == 1 = "a"
ConstantTrueArgument(a) == TRUE
AtMostOnce == TLCGet("level") < 10
UsesEnabled == ENABLED Next
Named == TypeOK

Symmetric == Permutations(S)
SymmetricTwice == Permutations(S) \cup Permutations({Given})
NoFunctions == {1, 2}
NotASet == 1
StateSymmetry == {x}

THEOREM Theorem == Spec => []TypeOK

BrokenSymmetry == 1 + "a"
TupleSymmetry == {<<Given>>, <<Given, Given>>}
=============================================================================
