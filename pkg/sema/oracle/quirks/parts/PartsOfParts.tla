---- MODULE PartsOfParts ----
\* Paths into what other paths selected, which took a LET along.
CONSTANT C, F(_)
VARIABLE u
Inside(a) == <<LET d == <<u, a>> IN <<<<d, 1>>, a>>, 1>>
Part == <<LET d == u IN <<<<d, 1>>, 2>>, 1>>
PartOf == Part!1
PartOfPart == PartOf!1!1
Deep == <<<<LET d == u IN <<<<d, 1>>, 2>>, 1>>, 2>>
DeepPart == Deep!1
DeepPart2 == DeepPart!1!1
Held == <<LET e == PartOf!1!1 IN <<e, 1>>, 3>>
Bound == \E y \in {1, 2} : <<LET d == <<u, y>> IN <<<<d, y>>, 1>>, 1>> = y
BoundPart(z) == Bound!(z)!1
BoundPart2(z) == BoundPart(z)!1
Value == <<LET d == F(u) IN <<d, 1>>, 1>>
ValueLabel == <<lab :: F(u), 1>>
ValueC == <<LET d == C IN <<d, 1>>, 1>>
Index == [i, j \in {1} |-> <<LET d == u IN <<d, i>>, j>>]
Indexed == <<Index[<<LET d == u IN d, 1>>[2], 1], 1>>
WithLambda == <<LET ap(G(_), a) == G(a) IN ap(LAMBDA b : <<b, u>>, 1), 1>>
Unclear(G(_), a) == <<LET d == G(u) IN <<d, a>>, 1>>
Arrow == [w \in {1} |-> <<LET d == <<w, u>> IN <<d, w>>, w>>]
RECURSIVE Rec(_)
Rec(n) == <<LET d == IF n = 0 THEN u ELSE Rec(n) IN <<d, n>>, 1>>
Fun[n \in {1}] == <<LET d == <<n, u, Fun>> IN <<d, n>>, 1>>
====
