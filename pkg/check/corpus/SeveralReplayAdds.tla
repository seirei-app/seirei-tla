---- MODULE SeveralReplayAdds ----
\* The second pass after an error finds more states.
EXTENDS Naturals, Sequences, TLC
VARIABLE x
Init == x = 0
Next == x' \in {x + 1, x + 10, x + 20}
Inv == x # 2 \/ x = "a"
====
