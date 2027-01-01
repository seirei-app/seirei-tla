---- MODULE AtInLet ----
CONSTANT f
A == [f EXCEPT ![1] = LET b == @ IN b]
====
