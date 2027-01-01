---- MODULE RootUseSteps ----
EXTENDS Naturals
CONSTANT C
Op == C
ASSUME A == TRUE
THEOREM T == Op = C
<1>1. USE A DEF Op
<1> HIDE A DEF Op
<1>2. HIDE DEF Op
<1> QED
====
