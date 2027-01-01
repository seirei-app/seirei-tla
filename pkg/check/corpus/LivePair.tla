---- MODULE LivePair ----
\* A door that opens and closes, and a counter that grows while it is open. Weak fairness of `Step` is not enough to
\* reach the end, and strong fairness is.
EXTENDS Integers, TLC
VARIABLES x, open

vars == <<x, open>>
Init == x = 0 /\ open = FALSE
Inits == x \in {0, 2} /\ open \in BOOLEAN
Toggle == open' = ~open /\ x' = x
Step == open /\ x < 2 /\ x' = x + 1 /\ open' = open
Next == Toggle \/ Step
Spec == Init /\ [][Next]_vars
SpecInits == Inits /\ [][Next]_vars
WeakEach == Spec /\ WF_vars(Toggle) /\ WF_vars(Step)
StrongStep == Spec /\ WF_vars(Toggle) /\ SF_vars(Step)
StrongInits == SpecInits /\ WF_vars(Toggle) /\ SF_vars(Step)
\* A subscript that only `Step` changes makes this strong fairness of `Step`.
StrongBySubscript == Spec /\ SF_x(Next) /\ WF_open(Next)
WeakBySubscript == Spec /\ WF_x(Next)
SpecStep == Init /\ [][Step]_vars /\ WF_vars(Step)
SpecStepUnfair == Init /\ [][Step]_vars
SpecStepInits == Inits /\ [][Step]_vars /\ WF_vars(Step)

Finishes == <>(x = 2)
Opens == []<>open
StepsForever == []<><<Step>>_vars
Both == Finishes /\ Opens
Never == <>(x = 5)
AlwaysSmall == [](x < 2)

\* A finite beginning violates this one.
NeverShut == x = 0 => []open

Shut == ~open

====
