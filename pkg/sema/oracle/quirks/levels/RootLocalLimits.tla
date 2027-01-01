---- MODULE RootLocalLimits ----
VARIABLE x
Op(a, F(_)) ==
  LET b == a'
      G(c) == <<c', a>>
      H(c) == F(c)
  IN H(1) = b
Bind(a) == \E i \in {a} : LET j == <<i, a>> IN j' = a
Inner(a) == LET k(F(_)) == F(a) IN k(LAMBDA p : p')
Deep(a) == [i \in {a} |-> [j \in {i} |-> LET v == j IN v']]
====
