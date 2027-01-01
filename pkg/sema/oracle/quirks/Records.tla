---- MODULE Records ----
x == 1
A == [x |-> x, y |-> 2]
B == A.x
C == [x : {x}, y : {2}]
D == [A EXCEPT !.x = x]
E == [x |-> [x |-> 1]].x.x
====
