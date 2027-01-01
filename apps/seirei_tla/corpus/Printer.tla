---- MODULE Printer ----
EXTENDS Integers, TLC, Sequences
VARIABLE x
S == {1, 2} \cup (1..3)
F[n \in 0..3] == IF n = 0 THEN 1 ELSE n * F[n - 1]
G == [n \in {i \in 1..5 : i > 3} |-> n + 1]
Long == [i \in 1..9 |-> 123456789]
Tie(n) == [i \in 1..n |-> 12345678]
Init == x = 1
Next == x' = 3 - x
Shown ==
  /\ PrintT(S) /\ PrintT(F) /\ PrintT(F[2]) /\ PrintT(F) /\ PrintT(G)
  /\ PrintT(<<SUBSET (1..3), G>>)
  /\ PrintT([a |-> {i \in 1..3 : i > x}, b |-> x])
  /\ PrintT([{1, 2} -> {3}]) /\ PrintT({1} \X {2}) /\ PrintT([a : {1}, b : {2}])
  /\ PrintT(UNION {1..2, {i \in 1..3 : i > 2}})
  /\ PrintT((1..3) \ {2}) /\ PrintT((1..3) \cap {2, x})
  /\ PrintT(SUBSET (1..12)) /\ PrintT(Seq(SUBSET {1}))
  /\ Print("a", TRUE) /\ PrintT(ToString(SUBSET {1}))
  /\ Print(Long, TRUE) /\ PrintT(Long)
  /\ PrintT(Tie(7)) /\ PrintT(Tie(8)) /\ Print(Tie(8), TRUE)
====
