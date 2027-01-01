---- MODULE LiveErrors ----
\* Evaluation errors in each place of a temporal formula. A configuration gives `Bad` the error, and the error comes
\* when `x` is 2. In the specifications and properties with `Init` in their name it comes when `x` is 0.
EXTENDS Integers, Sequences, TLC
VARIABLE x
CONSTANT Bad(_)

Init == x = 0
Next == x' = (x + 1) % 4
Spec == Init /\ [][Next]_x
At(v) == IF v = 2 THEN Bad(v) ELSE FALSE
AtInit(v) == IF v = 0 THEN Bad(v) ELSE FALSE

State == <>At(x)
Recurs == []<>At(x)
Action == []<><<At(x)>>_x
Primed == []<><<At(x')>>_x
Enabled == WF_x(At(x) /\ Next)
InitState == <>AtInit(x)
InitRecurs == []<>AtInit(x)
SpecFair == Spec /\ WF_x(At(x) /\ Next)
SpecRecurs == Spec /\ []<>At(x)
Constant == <>(x = 1 /\ Bad(2))
ConstantBound == \E n \in Bad(2) : <>(x = n)

Reach == <>(x = 9)
Small == x < 2
ASSUME PrintT("assumption")

Comparison(v) == v = "a"
Assertion(v) == Assert(v # v, "planted")
JavaArgument(v) == Head(v) = 1
NotBoolean(v) == v + 1
====
