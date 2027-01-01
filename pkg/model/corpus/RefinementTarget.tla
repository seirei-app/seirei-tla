-------------------------- MODULE RefinementTarget --------------------------
(* The specification that Refinement implements. *)
EXTENDS Naturals
CONSTANT Limit
VARIABLE value
Start(n) == value = n
Begin == value = 0
Step == value' = (value + 1) % Limit
Bounded == value < Limit
Spec == Begin /\ [][Step]_value
FairSpec == Spec /\ WF_value(Step)
WithArguments == Start(0) /\ [][Step]_value
Always == []Bounded
Below(n) == [](value < n)
BelowLimit == Below(Limit)
AllBelow == \A n \in 1..Limit : [](value < Limit + n)
Live == <>(value = 1)
LimitOnly == Limit > 0
Implication == Spec => Always
THEOREM Correct == Spec => Always
THEOREM CorrectToo == Spec => []Bounded /\ Live
ASSUME Limit = 0
=============================================================================
