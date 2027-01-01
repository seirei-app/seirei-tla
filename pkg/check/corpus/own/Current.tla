---- MODULE Current ----
EXTENDS Integers, TLC
VARIABLES b, a
Tlc == INSTANCE _TLCTrace
Json == INSTANCE _JsonTrace

Init == b = 1 /\ a = {2, 1}
Next == b < 3 /\ b' = b + 1 /\ a' = {b, b - 1}
State == PrintT(<<Tlc!_TLCState, Json!_TLCState>>)
Step == PrintT(<<Tlc!_TLCState, Json!_TLCState'>>)
Fields == DOMAIN Tlc!_TLCState = {"a", "b"} /\ Json!_TLCState.b = b
====
