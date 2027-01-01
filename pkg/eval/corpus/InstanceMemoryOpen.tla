---- MODULE InstanceMemoryOpen ----
EXTENDS TLC, Integers
CONSTANT C
Kept == TLCEval(TLCGet(50))
Added == TLCEval(TLCGet(50) + C)
Reset == TLCSet(51, 0)
Picked == RandomElement(1..1000000)
====
