---- MODULE RootPickRangeInParts ----
VARIABLE x
THEOREM TRUE
<1> PICK y \in {1}, <<z, w>> \in {x'} : x
<1> PICK v \in {x} : [](v = 1)
<1> QED
====
