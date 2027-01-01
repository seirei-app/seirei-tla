---- MODULE StandardActionsTarget ----
EXTENDS Integers, Sequences
VARIABLES a, b, s
Step == s' = SelectSeq(<<1, 2, 3>>, LAMBDA e : e > a) /\ a' = Len(s')
Can == ENABLED (a' = 1 /\ b' = 2 /\ SelectSeq(<<1, 2>>, LAMBDA e : e = b') = <<2>> /\ s' = <<>>)
====
