---- MODULE CountsOrder ----
\* Every check prints, which shows when it runs, in which state, and for which states it does not run.
EXTENDS Naturals, TLC
VARIABLE x

Init == x \in {0, 1, 0, 5} /\ PrintT(<<"init", x>>)
First == x' = (x + 1) % 4 /\ PrintT(<<"first", x, x'>>)
Second == x < 2 /\ x' \in {x, 5, 0} /\ PrintT(<<"second", x, x'>>)
Next == First \/ Second

ConstraintA == PrintT(<<"constraint a", x>>) /\ x < 5
ConstraintB == PrintT(<<"constraint b", x>>) /\ x # 3
StepA == PrintT(<<"action constraint a", x, x'>>) /\ x' # x
StepB == PrintT(<<"action constraint b", x, x'>>)
InvariantA == PrintT(<<"invariant a", x>>)
InvariantB == PrintT(<<"invariant b", x>>)
Wrong == PrintT(<<"wrong", x>>) /\ x # 2
StartA == PrintT(<<"implied init a", x>>)
StartB == PrintT(<<"implied init b", x>>)
WrongStart == PrintT(<<"wrong implied init", x>>) /\ x # 1
PropertyA == [][PrintT(<<"property a", x, x'>>)]_x
PropertyB == [][PrintT(<<"property b", x, x'>>)]_x
WrongStep == [][PrintT(<<"wrong property", x, x'>>) /\ x' # 2]_x
After == PrintT(<<"postcondition", TLCGet("level"), TLCGet("distinct")>>)
Shown == [x |-> x, text |-> PrintT(<<"alias", x>>)]
ASSUME PrintT("assume a")
ASSUME PrintT("assume b")
Constant == PrintT("constant definition")
====
