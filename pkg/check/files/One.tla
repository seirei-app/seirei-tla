---- MODULE One ----
EXTENDS Naturals, TLC
VARIABLE x
Init == x = 0
Next == x' = (x + 1) % 4
Below3 == x < 3
Small == x < 9
Big == x > 9
Takes(a) == a < 3
Said == PrintT("said")
Told == TLCGet("level") = 1 /\ PrintT("told")
Also == TLCGet("level") = 0 /\ PrintT("also")
Steps == []<>(x = 1)
Primed == x' = x
====
