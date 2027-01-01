---- MODULE EffectSeems ----
(* A definition that reads a register or a variable only inside a LAMBDA seems to be constant to TLC. It is *)
(* evaluated once at the start. Its value stands if it has one.                                            *)
EXTENDS Integers, TLC, FiniteSets
VARIABLES x, y, step
Reset == step = 0 /\ step' = 1 /\ TLCSet(0, 0)
Bump == TLCSet(0, TLCGet(0) + 1)
Count == IF Bump THEN TLCGet(0) ELSE 0
Now == TLCGet(0)
Init == TLCSet(0, 0) /\ x = 0 /\ y = 0 /\ step = 0
Ap(F(_), a) == F(a)
Seems == Ap(LAMBDA v : Bump \/ x' = 1, 0)
Seems2 == Ap(LAMBDA v : PrintT("seems") \/ x' = 1, 0)
Seems3 == Ap(LAMBDA v : v = 1 \/ (PrintT("seems3") /\ x' = 1), 0)
A1 == Reset /\ Seems /\ x' = Now /\ y' = 0
A2 == Reset /\ Seems2 /\ x' = Now /\ y' = 0
A3 == Reset /\ Seems3 /\ x' = Now /\ y' = 0
Next == A1 \/ A2 \/ A3 \/ A1 \/ A2
====
