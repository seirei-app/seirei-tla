---------------------------- MODULE InstanceCalls ----------------------------
(* Operators with arguments, and levels, behind an INSTANCE that substitutes. *)
EXTENDS Integers, Sequences
CONSTANT C
VARIABLES x, y

Y == INSTANCE InstanceCallsTarget WITH v <- x, b <- y
Shifted(n) == INSTANCE InstanceCallsTarget WITH v <- x + n, b <- y
One == INSTANCE InstanceNamesTarget WITH x <- 1

Init == x = 1 /\ y = 0
Next == UNCHANGED <<x, y>>
Step == [][Next]_<<x, y>>

Called == Y!Start(y = 0) /\ Step
CalledShifted == Shifted(2)!Start(y = 0) /\ Step
CalledWide == y = TRUE /\ Y!Wide /\ Step
CalledTwo == y = 0 /\ Y!Two /\ Step
NamedFalse == Init /\ One!IsTwo /\ Step

Spec == Init /\ Step
Operator == Y!Both(LAMBDA t : [](y = t))
Implied == Y!Live([](x = x))
Each == Y!Each({1, 2})
Temporal == Y!Start([](y = 0))
NamedTwo == One!IsTwo
NamedOne == One!IsOne

Primed == x' = x
Measured == Len(x)

CalledLocal == y = 0 /\ Y!Local
Nested == Y!Nested
===============================================================================
