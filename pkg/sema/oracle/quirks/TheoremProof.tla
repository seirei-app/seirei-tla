---- MODULE TheoremProof ----
EXTENDS Naturals
THEOREM T == TRUE
<1>1. TRUE OBVIOUS
<1> DEFINE q == 1
<1>2. q = 1 BY <1>1 DEF q
<1>3. QED BY <1>1, <1>2
A == T
====
