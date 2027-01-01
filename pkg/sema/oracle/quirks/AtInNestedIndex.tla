---- MODULE AtInNestedIndex ----
CONSTANT f
A == [f EXCEPT ![1] = [@ EXCEPT ![@] = 1]]
====
