---- MODULE ExitConstant ----
\* `TLCSet("exit", TRUE)` in a constant definition, which is evaluated before there is a search to end.
EXTENDS Integers, TLC
VARIABLE x

Exits == PrintT("exit") /\ TLCSet("exit", TRUE)
Init == x = 0
Next == x < 3 /\ x' = x + 1
Uses == x = 1 => Exits
====
