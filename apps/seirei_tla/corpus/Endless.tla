---- MODULE Endless ----
EXTENDS Integers, TLC
VARIABLE x
Init == x = {i \in 1..3 : i > 1}
Next == UNCHANGED x
Shown ==
  /\ PrintT({i \in Nat : i > 2}) /\ PrintT(((1..3) \ {2}) \cup Nat)
  /\ PrintT(Nat \cap {i \in Nat : i > 2})
  /\ PrintT([i \in Nat |-> i]) /\ PrintT(<<x, x \cup {9}>>)
  /\ x = {}
====
