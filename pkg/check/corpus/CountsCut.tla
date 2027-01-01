---- MODULE CountsCut ----
\* Constraints that cut initial and next states, and checks that only fail in a state that is cut.
EXTENDS Naturals
VARIABLE x

Init == x \in {0, 1, 7, 7}
Next == x' \in {x + 1, x + 2, x}
One == x = 0
Count == x < 9 /\ x' = x + 1

Small == x < 4
Odd == x # 2
Step == x' # x + 2
Near == x' < 3
Nothing == x > 100
NoStep == x' > 100

NotCut == x < 4
NotSeven == x # 7
NotFour == x # 4
NoJump == [][x' # x + 2]_x
NoFour == [][x' # 4]_x
StartsSmall == x < 7
====
