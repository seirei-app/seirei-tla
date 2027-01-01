---- MODULE RootInstanceStep ----
EXTENDS Naturals
CONSTANT C
THEOREM TRUE
<1>1. INSTANCE Library WITH K <- C
<1>2. Op = C BY Fact DEF Op
<1> QED BY <1>2, Fact
====
