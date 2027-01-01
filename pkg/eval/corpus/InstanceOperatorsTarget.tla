---- MODULE InstanceOperatorsTarget ----
EXTENDS Sequences, TLC, Integers
CONSTANT c
Inc(x) == x + c
Selected == SelectSeq(<<1, 2, 3, 4>>, LAMBDA x : x > c)
Evaluated == <<TLCEval(1..c), TLCEval(1..2)>>
Fails == TLCEval(Head(SubSeq(<<1>>, c, 1)))
====
