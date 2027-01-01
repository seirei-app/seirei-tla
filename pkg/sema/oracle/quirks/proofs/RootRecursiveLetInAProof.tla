---- MODULE RootRecursiveLetInAProof ----
VARIABLE x
THEOREM T == x
<1> DEFINE Op(a) == LET RECURSIVE R(_) R(b) == R(b) IN R(a)
<1>1 x = Op(x)!1
<1>2 @ = Op(x)!1!1
<1> DEFINE J == INSTANCE SumInLet WITH v <- x
<1> QED BY <1>1!1, J!Op
====
