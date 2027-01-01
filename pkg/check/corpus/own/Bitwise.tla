---- MODULE Bitwise ----
LOCAL INSTANCE Integers
And(x, y) == IF x = 1 /\ y = 1 THEN 1 ELSE 0
====
