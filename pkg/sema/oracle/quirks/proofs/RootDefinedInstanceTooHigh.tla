---- MODULE RootDefinedInstanceTooHigh ----
VARIABLE x
THEOREM T == x
<1>1. DEFINE One == 1
   I == INSTANCE Vary WITH v <- {
   x'}
<1> QED
====
