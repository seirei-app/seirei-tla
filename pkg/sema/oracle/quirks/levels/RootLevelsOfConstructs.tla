---- MODULE RootLevelsOfConstructs ----
EXTENDS Naturals
CONSTANT C, F(_)
VARIABLES x, y
Const == IF C THEN 1 ELSE F(C)
State == [i \in 1..2 |-> <<x, {y, i}>>]
Act == /\ x' = [x EXCEPT !.a = @ + y, ![1].b = @']
       /\ UNCHANGED y
Temp == (x = 1 ~> y = 2) /\ WF_<<x, y>>(Act) /\ SF_x(x' = 1)
Can == ENABLED Act
Later == Act \cdot Act
Hidden == \EE z : [](z = x)
Every == \AA z : <>(z = x)
Chosen == CHOOSE i \in {x'} : i = y
Any == CHOOSE i : i = x'
Cases == CASE x = 1 -> y [] x' = 2 -> 1 [] OTHER -> 3
Sets == (SUBSET {x}) \cup ((UNION {y}) \cap (DOMAIN x))
Fields == [a : {x}, b : {1}].a
Product == {x} \X {1} \X {y'}
a \o b == <<a, b'>>
Str == "a" \o "b"
====
