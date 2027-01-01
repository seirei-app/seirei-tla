---- MODULE Nested ----
VARIABLE w
Deep == INSTANCE Shifts WITH v <- w
Use == Deep!Next
====
