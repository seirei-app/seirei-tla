---- MODULE RootTakePickWitness ----
EXTENDS Naturals
CONSTANT C
THEOREM T == \A x \in Nat : \A y : \E z \in Nat : z = x
<1>1. TAKE x \in Nat
<1> TAKE y
<1>2. HAVE x = y
<1>3. PICK a, b \in Nat, <<c, d>> \in Nat \X Nat : a = b /\ c = d
  BY <1>2
<1>4. PICK e : e = a BY <1>3, <1>3!(1, 2, 3, 4)
<1>5. WITNESS a \in Nat, e
<1> QED BY <1>1, <1>2, <1>3, <1>4, <1>5, a = b, <1>3!1, <1>1!1, <1>5!2
====
