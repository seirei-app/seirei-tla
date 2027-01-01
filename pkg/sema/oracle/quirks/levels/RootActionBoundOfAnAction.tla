---- MODULE RootActionBoundOfAnAction ----
VARIABLE x
Op == \E i \in {x'} : x = i
Map == [i \in {x'} |-> i]
Other == \A i \in {x} : [](x = i)
====
