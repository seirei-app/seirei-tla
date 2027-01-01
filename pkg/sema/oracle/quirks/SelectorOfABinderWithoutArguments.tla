---- MODULE SelectorOfABinderWithoutArguments ----
A == \E a \in {1} : a = 1
B == A!(1, 2)
====
