---- MODULE RootPrimeInADefineStep ----
VARIABLE x
THEOREM T == x
<1> DEFINE Good == x'
           Bad == (x')'
<1> QED
====
