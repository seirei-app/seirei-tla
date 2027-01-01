---- MODULE FreeSection ----
RECURSIVE A
B(n) == n
A == B(A)
RECURSIVE Same(_)
Same(a) == a
====
