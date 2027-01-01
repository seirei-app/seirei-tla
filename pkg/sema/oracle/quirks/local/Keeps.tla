---- MODULE Keeps ----
EXTENDS Naturals
LOCAL Hidden == 1
LOCAL INSTANCE Sequences
LOCAL Inst == INSTANCE Values
Shown == Hidden + Len(<<1>>)
Through == Inst!Value
LOCAL Fun[x \in Nat] == x
LOCAL a ++ b == a + b
====
