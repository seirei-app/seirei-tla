---- MODULE RootPartOfPartDirect ----
Keep(a) == a
J(p) == INSTANCE PartsOfParts WITH u <- ENABLED p, C <- 1, F <- Keep
InsideA(q) == J(q)!Inside(2)!1
InsideB(q, r) == J(q)!Inside(r)!1!1
InsideC(q, r) == J(q)!Inside(r)!1!1!1
Part(q) == J(q)!Part!1
PartOf(q) == J(q)!PartOf!1
PartOf1(q) == J(q)!PartOf!1!1
PartOf2(q) == J(q)!PartOf!1!1!1
PartOfPart(q) == J(q)!PartOfPart!1
PartOfPart1(q) == J(q)!PartOfPart!1!1
DeepPart(q) == J(q)!DeepPart!1
DeepPart1(q) == J(q)!DeepPart!1!1
DeepPart11(q) == J(q)!DeepPart!1!1!1
DeepPart2(q) == J(q)!DeepPart2!1
DeepPart21(q) == J(q)!DeepPart2!1!1
Held(q) == J(q)!Held!1
Held1(q) == J(q)!Held!1!1!1
HeldE(q) == J(q)!Held!1!e
Bound(q, r) == J(q)!Bound!(r)!1!1
Bound1(q, r) == J(q)!Bound!(r)!1!1!1!1
BoundPart(q, r) == J(q)!BoundPart(r)!1
BoundPart2(q, r) == J(q)!BoundPart2(r)!1
Value(q) == J(q)!Value!1
ValueLabel(q) == J(q)!ValueLabel!lab
ValueC(q) == J(q)!ValueC!1
Index(q, r) == J(q)!Index!(r, 2)!1
Index2(q, r) == J(q)!Index!(1, r)
Indexed(q) == J(q)!Indexed!1
Indexed2(q) == J(q)!Indexed!1!2
Indexed21(q) == J(q)!Indexed!1!2!1
WithLambda(q) == J(q)!WithLambda!1
Arrow(q, r) == J(q)!Arrow!(r)!1
Rec(q, r) == J(q)!Rec(r)!1
Fun(q, r) == J(q)!Fun!(r)!1
Third(q) == Part(q)
====
