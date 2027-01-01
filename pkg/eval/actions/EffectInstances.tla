---- MODULE EffectInstances ----
(* An expression that counts replaces a constant of a module. In an action TLC evaluates it at each place. *)
EXTENDS Integers, TLC, FiniteSets
VARIABLES x, y, step
Reset == step = 0 /\ step' = 1 /\ TLCSet(0, 0)
Bump == TLCSet(0, TLCGet(0) + 1)
Count == IF Bump THEN TLCGet(0) ELSE 0
Now == TLCGet(0)
Init == TLCSet(0, 0) /\ x = 0 /\ y = 0 /\ step = 0
J == INSTANCE EffectInstancesTarget WITH c <- Count, u <- x, v <- y
A1 == Reset /\ J!Use
A2 == Reset /\ J!Value
A3 == Reset /\ J!Let
A4 == Reset /\ J!En /\ x' = Now /\ y' = 0
A5 == Reset /\ J!Args
Next == A1 \/ A2 \/ A3 \/ A4 \/ A5
====
