---- MODULE Steps ----
EXTENDS Naturals, Sequences, TLC
CONSTANTS P, none
\* TLC shows the variables in this order.
VARIABLES q, s, x

vars == <<q, s, x>>
Init == x \in {0, 1} /\ s = {} /\ q = none
Up(n, p) == x < 3 /\ x' = x + n /\ s' = s \cup {"a\"b", p} /\ q' = p
Reset == x = 3 /\ x' = 0 /\ UNCHANGED <<q, s>>
Late == x' = x /\ s' = s /\ q' = q /\ x > 5
Next == (\E n \in {1, 2}, p \in P : Up(n, p)) \/ Reset \/ Late

Below3 == x < 3
Below2 == x < 2
Negative == x < 0
Never3 == [][x' # 3]_vars
Starts0 == x = 0

Few == x < 4
FewActions == x' # 2

Shown == [y |-> x, twice |-> [i \in 1..2 |-> x], level |-> TLCGet("level")]
ShownNext == [y |-> x', z |-> 1]
ShownNumber == x
ShownBroken == [y |-> Head(<<>>)]
ShownNested == [b |-> [z |-> x, a |-> 1], a |-> SUBSET {x}]

Silent == TRUE
Told == TLCGet("level") = 0 /\ PrintT("told")
Wrong == FALSE

\* A next state without q, and an initial state without it.
NextPartial == x' = x + 1 /\ s' = s
InitPartial == x = 0 /\ s = {}

\* An error in the third state.
NextBroken == x < 3 /\ x' = x + 1 /\ UNCHANGED <<q, s>> /\ (x = 2 => x' = "a")

\* Actions without a name, and one whose argument is an operator.
NextUnnamed == (x < 3 /\ x' = x + 1 /\ UNCHANGED <<q, s>>) \/ (x = 0 /\ x' = 2 /\ UNCHANGED <<q, s>>)
Add(F(_), k) == x < 3 /\ x' = F(k) /\ UNCHANGED <<q, s>>
Plus(k) == x + k
NextOperator == \E k \in {1} : Add(Plus, k)
====
