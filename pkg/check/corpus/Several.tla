---- MODULE Several ----
\* More than one violation or error in a run. Most of them only show with `-continue`.
EXTENDS Integers, TLC
VARIABLES x, y

Init == x = 0 /\ y = 0
Inits == x \in 0..3 /\ y \in {0, 1}
Right == x < 4 /\ x' = x + 1 /\ y' = y
Left == x > 0 /\ x' = x - 1 /\ y' = y
Flip == y' = 1 - y /\ x' = x
Walk == Right \/ Left \/ Flip
OneWay == Right \/ (x = 2 /\ y = 0 /\ x' = 0 /\ y' = 1)
FailsAtTwo == Right \/ (x = 2 /\ Assert(y = 1, "two") /\ Flip) \/ Flip
ComparesAtTwo == Right \/ (x = 2 /\ y = "a" /\ Flip) \/ Flip
FailsAndStops == (x = 1 /\ Assert(FALSE, "one")) \/ (x < 3 /\ Right)
ForkThenStop == x = 0 /\ x' \in 1..3 /\ y' = 0

NotTwo == x # 2
NotThree == x # 3
NotOne == x # 1
NoFlip == [][y' = y]_y
NoLeft == [][x' >= x]_x
NoBigStep == [][x' < 3]_x
InvariantFails == x = 3 => x = "a"
InvariantAsserts == Assert(x # 2, <<"asserted", x>>)
PropertyFails == [][x' = 3 => x = "a"]_x
SmallCut == x < 3
StartsSmall == x < 2
StartsAtZero == x = 0
Shown == [at |-> x, and |-> y]
====
