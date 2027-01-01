---- MODULE EvaluatedOnceTarget ----
EXTENDS Integers, TLC
VARIABLE v
Bare == v = 7 /\ TLCEval(PrintT("instance"))
====
