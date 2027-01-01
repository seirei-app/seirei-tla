---- MODULE RootLocalThenInner ----
LOCAL A == 1
---- MODULE Inner ----
B == A
====
INSTANCE Inner
C == B
====
