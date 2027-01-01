---- MODULE RootDefine ----
EXTENDS Naturals
CONSTANT C
VARIABLE x
THEOREM T == x = x
<1> DEFINE Next == x' = x
         f[i \in Nat] == IF i = 0 THEN C ELSE f[i - 1]
         I(k) == INSTANCE Library WITH K <- k
<1>a DEFINE Add(p, q) == p + q + C
<1>1. Next => Add(1, 2) = f[1] + I(3)!Op BY DEF Next, Add, f, I, I!Op, <1>a
<1>2. x = x
  <2> Here == x
  <2> QED BY <1>1 DEF Here, Add
<1> Here == C
<1> QED BY DEF Here
====
