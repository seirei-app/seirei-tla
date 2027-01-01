---- MODULE Counter ----
EXTENDS Integers, TLC
CONSTANT N
VARIABLE x
Init == x = 0
Next == x' = (x + 1) % N
Spec == Init /\ [][Next]_x
Stop == x < N - 1 /\ x' = x + 1
Small == x < 2
Positive == x >= 0
True == TRUE
Grows == [][x' > x]_x
StartsAtOne == x = 1
Empty == \A i \in {} : []<>(x = i)
Fails == x < 2 \/ x = "a"
Asserted == Next /\ Assert(x < 1, "x is too big")
Broken == x' = x + 1 /\ x = "a"
ASSUME N > 1
====
