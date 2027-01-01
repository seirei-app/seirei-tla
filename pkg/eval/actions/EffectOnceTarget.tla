---- MODULE EffectOnceTarget ----
LOCAL INSTANCE Integers
LOCAL INSTANCE TLC
Bump == TLCSet(0, TLCGet(0) + 1)
Now == TLCGet(0)
Count == IF Bump THEN Now ELSE 0
OnceBumped == TLCEval(Bump)
====
