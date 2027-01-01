---- MODULE EffectInstancesTarget ----
EXTENDS Integers, TLC
CONSTANT c
VARIABLES u, v
Use == u' = c /\ v' = c
Value == u' = c + c /\ v' = TLCGet(0)
Let == LET n == c IN u' = n /\ v' = n + n
En == ENABLED (u' = c + c /\ v' = c)
Arg(a) == u' = a /\ v' = a
Args == Arg(c)
====
