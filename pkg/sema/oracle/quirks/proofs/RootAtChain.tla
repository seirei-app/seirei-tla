---- MODULE RootAtChain ----
EXTENDS Naturals
CONSTANTS a, b
THEOREM a = b
<1>1. a = b + 1 OBVIOUS
<1>2. @ = a * 2 OBVIOUS
<1>3. @ > 3 OBVIOUS
<1> @ < 4 + a BY <1>3
<1> SUFFICES a = 1 OBVIOUS
<1>4. @ = b OBVIOUS
<1> QED BY <1>2, <1>4
====
