---- MODULE RootPathIntoNewClause ----
VARIABLE x
THEOREM T == x
<1>1 ASSUME NEW w PROVE x OBVIOUS
<1>2 x BY <1>1!1!1
<1> QED
====
