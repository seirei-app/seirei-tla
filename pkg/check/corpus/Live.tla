---- MODULE Live ----
\* Temporal properties over a counter modulo 3, with and without fairness.
EXTENDS Integers, Sequences, TLC
VARIABLE x

Init == x = 0
Next == x' = (x + 1) % 3
Up == x < 2 /\ x' = x + 1
Back == x = 2 /\ x' = 0
Go(n) == x = n /\ Next
Spec == Init /\ [][Next]_x
Fair == Spec /\ WF_x(Next)

\* Other conjuncts of the specification than a fairness condition for the whole of Next.
FairEach == Spec /\ \A n \in 0..2 : WF_x(Go(n))
Repeats == Spec /\ []<>(x = 1)
Settles == Spec /\ <>[](x = 1)
Reaches == Spec /\ <>(x = 2)
Steps == Spec /\ []<><<Next>>_x
OnlyFewUp == Spec /\ <>[][~Up]_x
Chooses == Spec /\ (WF_x(Next) \/ <>[](x = 1))
\* No behavior meets these.
Impossible == Fair /\ <>[](x = 1)
ImpossibleState == Spec /\ []<>(x = 7)

Reach == <>(x = 2)
Recur == []<>(x = 2)
Recurs == Spec /\ Recur
Stay == <>[](x = 2)
StaySmall == <>[](x < 3)
Lead == x = 0 ~> x = 2
WeakUp == WF_x(Up)
StrongBack == SF_x(Back)
TakesBack == []<><<Back>>_x
OnlyUp == <>[][Up]_x
OnlyNext == <>[][Next]_x
Each == \A n \in 0..2 : []<>(x = n)
Some == \E n \in 0..2 : <>[](x = n)
Nested == \E k \in 1..2 : \A n \in 0..2 : x = n ~> x = k
IfState == IF x = 0 THEN <>(x = 2) ELSE [](x = 9)
NotEver == ~<>(x = 2)
Local == LET two == x = 2 Often(p) == []<>p IN here:: Often(two)
Often(p) == []<>p
RECURSIVE Reaches2(_)
Reaches2(n) == IF n = 0 THEN <>(x = 2) ELSE Reaches2(n - 1)
Recursive == Reaches2(2)
Deep == []<>(x = 1 /\ <>(x = 2 /\ <>[](x = 2)))
Either == <>[](x = 0) \/ []<>(x = 1)
CanStep == []<>(ENABLED Up)

\* Checked without the fairness of the specification, on the states and steps themselves.
Small == [](x < 2)
SmallStep == [][x' < 2]_x
SmallAndLate == [](x < 2) /\ <>(x = 4)
StartAndLate == x = 0 /\ [][x' = (x + 1) % 3]_x /\ <>(x = 4)
StepsAndOften == [][x' < 2]_x /\ []<>(x = 4)

\* A finite beginning violates these.
NeverTwo == x = 0 => [](x # 2)
NeverOne == x = 0 => [](x # 1)
NeverZero == x = 0 => [](x # 0)
NeverTwoAndOften == (x = 0 => [](x # 2)) /\ []<>(x = 1)
NeverTwoUnlessOften == [](x # 2) \/ []<>(x = 1)

\* The values of their constants decide these.
TrivialImplies == <>[]TRUE => TRUE
TrivialReach == <>TRUE
TrivialEach == \A n \in {} : <>(x = n)
TrivialSome == \E n \in {} : <>(x = n)
TrivialNever == <>FALSE
TrivialStep == []<><<FALSE>>_x

\* Refused.
WhilePlus == (x < 2) -+-> (x < 3)
Hidden == \EE y : <>(y = x)
Universal == \AA y : <>(y = x)
ByCase == CASE x = 0 -> <>(x = 1) [] OTHER -> <>(x = 2)
OpenBound == \E n \in {x} : <>(x = n)
OpenBoundState == <>(\E n \in {x} : n = 2)

NotTwo == x # 2
Cut == x < 2
CutStep == x' # 0
CutAll == x > 5
CutInside == x # 1

Alias == [x |-> x, next |-> x', level |-> TLCGet("level")]
AliasHidesX == [double |-> 2 * x]
AliasFails == [x |-> x, bad |-> IF x = 1 THEN Head(<<>>) ELSE 1]
Post == PrintT(<<"postcondition", TLCGet("distinct"), TLCGet("level")>>)
PostFails == PrintT(<<"postcondition", TLCGet("distinct")>>) /\ TLCGet("distinct") = 0

Prints == <>(PrintT(<<"state", x>>) /\ x = 4)
PrintsOnce == <>(PrintT("state") /\ x = 4)
Exits == <>(TLCSet("exit", x = 1) /\ x = 2)
NextExits == Next /\ TLCSet("exit", x = 1)
SpecExits == Init /\ [][NextExits]_x
ASSUME PrintT("assumption")
====
