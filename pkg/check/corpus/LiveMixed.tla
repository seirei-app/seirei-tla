---- MODULE LiveMixed ----
EXTENDS Integers
VARIABLE x
Init == x = 0
Next == x' = (x + 1) % 5
Spec == Init /\ [][Next]_x
WithRecurringStep == x = 0 => ([](x # 3) /\ []<><<Next>>_x)
WithFairness == x = 0 => ([](x # 3) /\ WF_x(Next))
InBranch == IF x = 0 THEN [](x # 3) ELSE WF_x(Next)
InDisjunction == [](x # 3) \/ (x = 1 /\ []<><<Next>>_x)
Denied == ~(x = 0 /\ (<>(x = 3) \/ <>[][Next]_x))
\* No state violates the part without a step, so only the whole behavior does.
OnlyStep == x = 0 => ([](x # 7) /\ []<><<Next>>_x)
====
