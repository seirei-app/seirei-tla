---- MODULE Inside ----
EXTENDS Integers
VARIABLE x
Init == x = 0
Next == x' = 1 - x
Small == x < 1
====

---- CONFIG Inside ----
INIT Init
NEXT Next
INVARIANT Small
====
