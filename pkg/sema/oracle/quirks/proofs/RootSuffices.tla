---- MODULE RootSuffices ----
EXTENDS Naturals
CONSTANT C
THEOREM T == \A x \in Nat : x = C => x = C
<1>1. SUFFICES ASSUME NEW x \in Nat, x = C PROVE x = C
  OBVIOUS
<1>2. x = C BY <1>1, <1>1!1!2
<1>3. SUFFICES x = C BY <1>2
<1>4. SUFFICES ASSUME x = C PROVE FALSE OBVIOUS
<1> QED BY <1>2, x = C, <1>3, <1>4
====
