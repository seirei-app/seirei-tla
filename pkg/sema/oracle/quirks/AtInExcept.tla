---- MODULE AtInExcept ----
CONSTANT f
A == [f EXCEPT ![1] = @]
B == [f EXCEPT ![1] = <<@, @>>, ![2][3].g = @]
C == [f EXCEPT ![1] = [@ EXCEPT !.a = @]]
D == [f EXCEPT ![1] = {@ : c \in {@}}]
====
