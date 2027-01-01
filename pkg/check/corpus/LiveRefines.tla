---- MODULE LiveRefines ----
\* Fairness and temporal properties inside of an instance with a refinement mapping.
EXTENDS Integers
VARIABLE x

---- MODULE Phase ----
VARIABLE late
Init == late = FALSE
Turn == late' = ~late
Spec == Init /\ [][Turn]_late /\ WF_late(Turn)
Arrives == <>late
Fair == WF_late(Turn)
====

Init == x = 0
Next == x' = (x + 1) % 4
Spec == Init /\ [][Next]_x
Fair == Spec /\ WF_x(Next)
Low == x < 2 /\ Next
Lazy == Spec /\ WF_x(Low)

Phase == INSTANCE Phase WITH late <- x > 1
Numbered(n) == INSTANCE Phase WITH late <- x = n

\* The specification of the module inside, as the specification and as a property.
Implements == Phase!Spec
Arrives == Phase!Arrives
FifthArrives == Numbered(5)!Arrives
FairInside == Spec /\ Phase!Fair
Wraps == []<>(x = 0)
====
