---- MODULE SelectorsOfSyntax ----
EXTENDS Naturals
CONSTANT S, f
Cond == IF TRUE THEN 1 ELSE 2
Cases == CASE TRUE -> 1 [] FALSE -> 2 [] OTHER -> 3
Conj == /\ TRUE
        /\ FALSE
Rec == [a |-> 1, b |-> 2]
RecSet == [a : S, b : S]
Ex == [f EXCEPT ![1] = 2]
Fn == [S -> S]
App == f[1]
Sel == f.a
A == <<Cond!1, Cond!2, Cond!3>>
B == <<Cases!1!1, Cases!2!2, Cases!3!2>>
C == <<Conj!1, Conj!2>>
D == <<Rec!1, Rec!2, RecSet!2>>
E == Ex!1
F == <<Fn!1, Fn!2, Fn!<<, Fn!>> >>
G == <<App!1, App!2, Sel!1>>
====
