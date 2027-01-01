---- MODULE Verdicts ----
\* One violation of each kind, and combinations of them.
EXTENDS Naturals, TLC
VARIABLES x, y

Init == x = 0 /\ y = 0
Inits == x \in 0..2 /\ y = 0
Loop == x' = (x + 1) % 5 /\ y' = y
Up == x < 3 /\ x' = x + 1 /\ y' = y
Side == y' = 1 - y /\ x' = x
Never == FALSE /\ UNCHANGED <<x, y>>
Both == Up \/ Side
Fork == x < 3 /\ x' \in {x + 1, x + 2} /\ y' \in {0, 1}
Spec == Init /\ [][Loop]_<<x, y>>
SpecUp == Init /\ [][Up]_<<x, y>>
SpecFair == Spec /\ WF_x(Loop)

NotTwo == x # 2
NotThree == x # 3
NotZero == x # 0
StartsAtZero == x = 0
StartsAtOne == x = 1
NoStepToTwo == [][x' # 2]_x
NoStepToThree == [][x' # 3]_<<x, y>>
OnlyUp == [][x' > x]_x
AlwaysSmall == [](x < 2)
Implied == StartsAtOne /\ [][x' # 2]_x /\ [](x < 3)

Yes == TLCGet("distinct") > 0
No == TLCGet("distinct") = 0
Prints == PrintT(<<"postcondition", TLCGet("distinct")>>)
Fails == Assert(FALSE, "postcondition failed")
Broken == 1 = "a"
Number == TLCGet("distinct")
ConstantYes == TRUE
ConstantNo == 1 = 2
====
