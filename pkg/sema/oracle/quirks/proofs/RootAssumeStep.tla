---- MODULE RootAssumeStep ----
EXTENDS Naturals
CONSTANT C
THEOREM T == ASSUME NEW x \in Nat, x > 1 PROVE x > 0
<1>1. ASSUME NEW y \in Nat, y = x PROVE y > 0
  <2>1. y = x BY <1>1!2
  <2> QED BY <1>1, <2>1, T!2
<1>2. x > 0 BY <1>1
<1>3. ASSUME NEW y PROVE y = x
  OMITTED
<1> QED BY <1>1
====
