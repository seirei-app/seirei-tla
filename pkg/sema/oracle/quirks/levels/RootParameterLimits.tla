---- MODULE RootParameterLimits ----
VARIABLE x
None(a) == 1
Same(a) == a
Once(a) == a'
Keep(a) == UNCHANGED a
Set(a) == {a}
Box(a) == []a
Act(a, v) == [][a]_v
Fair(a, v) == WF_v(a) /\ SF_v(a)
Both(a, b) == Once(a) /\ Set(b) = a
Apply(F(_, _), a, b) == F(a, x) /\ F(x', b)
Pass(G(_, _), a) == Apply(G, a, 1)
Nested(H(_)) == Apply(LAMBDA p, q : H(p) /\ q, 1, 2)
Use == Pass(LAMBDA p, q : p = q, x)
Plus(F(_, _)) == F(1, 2)
UsePlus == Plus(=) /\ Plus(\in) /\ Plus(~>)
Cond(F(_), a) == IF a THEN F(a') ELSE F(1)
====
