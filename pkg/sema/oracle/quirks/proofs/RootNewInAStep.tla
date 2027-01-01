---- MODULE RootNewInAStep ----
VARIABLE x
THEOREM T == x
<1>1. ASSUME NEW y \in
     []x PROVE TRUE
<1> QED
====
