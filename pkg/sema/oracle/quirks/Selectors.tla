---- MODULE Selectors ----
EXTENDS Naturals
Op(a) == <<a + 1, {a, 2}>>
A == Op(5)!1
B == Op(5)!1!2
C == Op(5)!1!<<
D == Op(5)!1!>>
E == Op(5)!2!1
F == Op(5)!:
G == Op(5)!<<
====
