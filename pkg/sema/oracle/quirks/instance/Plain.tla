---- MODULE Plain ----
EXTENDS Naturals
CONSTANT N, F(_), _##_
VARIABLE x, y
Op(a) == <<N, F(a), a ## x, y>>
Next == x' = x + N /\ UNCHANGED y
Fun[i \in Nat] == i + N
THEOREM Fact == N = N
ASSUME Given == N = N
Lab == lab:: N + x
====
