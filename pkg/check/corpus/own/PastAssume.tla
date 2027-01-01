---- MODULE PastAssume ----
EXTENDS TLC, TLCExt
VARIABLES x, b, a
ASSUME PrintT(Trace)
Init == x = 1 /\ a = 1 /\ b = 1
Next == UNCHANGED <<x, a, b>>
====
