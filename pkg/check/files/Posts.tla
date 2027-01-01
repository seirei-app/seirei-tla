---- MODULE Posts ----
EXTENDS Naturals, TLC
CONSTANT K
Good == TRUE
LOCAL Hidden == PrintT("hidden")
Bad == FALSE
Level == TLCGet("level") = 0 /\ PrintT("level")
Takes(a) == a
Unassigned == K = 1
Error == 1 = "a"
Number == 3
====
