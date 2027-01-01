---- MODULE Shifts ----
VARIABLE v
Next == v' = v
Later(a) == a' = v
Two == (v' = 1) /\ {v} = 1
Box == [v' = 1]_v
====
