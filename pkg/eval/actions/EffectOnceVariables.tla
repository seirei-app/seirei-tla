---- MODULE EffectOnceVariables ----
EXTENDS Integers, TLC, EffectOnceTarget
VARIABLES u, v
Once == TLCEval(Bump) /\ TLCEval(Bump)
Enables == ENABLED (TLCEval(Bump) /\ u' = 1 /\ v' = 2 /\ TLCEval(u' + v') = 3 /\ TLCEval(Bump))
====
