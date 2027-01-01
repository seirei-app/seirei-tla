---- MODULE AtAsArgument ----
CONSTANT f
Id(a) == a
A == [f EXCEPT ![1] = Id(@)]
====
