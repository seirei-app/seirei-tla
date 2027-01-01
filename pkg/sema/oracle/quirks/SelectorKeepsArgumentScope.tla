---- MODULE SelectorKeepsArgumentScope ----
Op(a) == \E b \in {1} : <<a, b>> = 1
A(b) == Op(b)!(b)
B(b) == Op(b)!(b)!1
====
