---- MODULE InstanceMemoryClosed ----
EXTENDS TLC
Kept == TLCEval(TLCGet(50))
====
