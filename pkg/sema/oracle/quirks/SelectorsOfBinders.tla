---- MODULE SelectorsOfBinders ----
CONSTANT S
Ex == \E a \in S, b, c \in S : a = b
Ch == CHOOSE a \in S : a = a
Un == CHOOSE a : a = a
Su == {a \in S : a = a}
Al == {a : a \in S}
Fn == [a \in S |-> a]
A == <<Ex!(1, 2, 3), Ex!1, Ex!2, Ex!(1, 2, 3)!1>>
B == <<Ch!(1), Ch!1, Un!(1), Su!(1), Su!1, Al!(1), Fn!(1), Fn!1>>
Op(F(_)) == F(1)
C == <<Op(Ch!@), Op(Un!@)>>
====
