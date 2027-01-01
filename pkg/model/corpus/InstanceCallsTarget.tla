------------------------- MODULE InstanceCallsTarget -------------------------
VARIABLES v, b
Start(k) == v = 1 /\ k
Both(k(_)) == v = 1 /\ k(0)
Live(k) == v = 0 => k
Each(S) == \A i \in S : [](v = i)
Wide == v = 1 /\ b
Two == v = 1 /\ v = 2
Local == LET first == v = 1 IN first /\ LET step == [][v' = v /\ b' = b]_<<v, b>> IN step
Nested == \A k \in {1, 2} : LET near(j) == {j, k} IN \A n \in near(1) : [](v # n)
===============================================================================
