---- MODULE LevelsConstAct ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLE x
L == TLCGet("level")
Init == x = 0
Next == x < 3 /\ x' = x + 1
Q == TLCGet("action")
D == TLCGet("duration")
Inv == PrintT(<<Q.name, D < 50>>)
====
