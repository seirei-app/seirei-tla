---- MODULE LiveMany ----
EXTENDS Integers
VARIABLE x
A(i) == x = i /\ x' = (i + 1) % 14
Next == \E i \in 0..13 : A(i)
Spec == x = 0 /\ [][Next]_x
StepsRecur == Spec /\ \A i \in 0..13 : []<><<A(i)>>_x
Fair == Spec /\ WF_x(Next)
Last == []<>(x = 13)
StatesRecur == (\A i \in 0..13 : []<>(x = i)) => []<>(x = 15)
SomeIsLeft == \E i \in 0..13 : <>[](x # i)
SomeStepStops == \E i \in 0..13 : <>[][~A(i)]_x
====
