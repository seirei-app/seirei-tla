---- MODULE RootStepNames ----
EXTENDS Naturals
CONSTANT C
Double(a) == a + a
THEOREM T == C = C
<1>1. C = C OBVIOUS
<1>two C + 0 = C BY <1>1
<1>3. Double(1) = 2 BY <1>1, <1>two DEF Double
<1>4. CASE C = 1
  <2>1. <1>1 /\ <1>3
    BY <1>4
  <2> QED BY <2>1, T
<1> QED BY <1>1, <1>3, <1>4
====
