---- MODULE ExitAssume ----
\* `TLCSet("exit", TRUE)` before the search starts.
EXTENDS Integers, TLC
VARIABLE x

ASSUME TLCSet("exit", TRUE)
Init == x \in 0..1
Next == x < 6 /\ x' = x + 1
Wrong == x # 1
WrongLater == x # 3
====
