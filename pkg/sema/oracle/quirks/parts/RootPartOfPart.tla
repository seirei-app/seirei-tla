---- MODULE RootPartOfPart ----
Keep(a) == a
Outer == <<LET J(p) == INSTANCE PartsOfParts WITH u <- ENABLED p, C <- 1, F <- LAMBDA a : <<a, 1>> IN J(1)!Part, 1>>
P == Outer!1
InsideA(q) == P!1!J(q)!Inside(2)!1
InsideB(q, r) == P!1!J(q)!Inside(r)!1!1
InsideC(q, r) == P!1!J(q)!Inside(r)!1!1!1
Part(q) == P!1!J(q)!Part!1
PartOf(q) == P!1!J(q)!PartOf!1
PartOf1(q) == P!1!J(q)!PartOf!1!1
PartOf2(q) == P!1!J(q)!PartOf!1!1!1
PartOfPart(q) == P!1!J(q)!PartOfPart!1
PartOfPart1(q) == P!1!J(q)!PartOfPart!1!1
DeepPart(q) == P!1!J(q)!DeepPart!1
DeepPart1(q) == P!1!J(q)!DeepPart!1!1
DeepPart11(q) == P!1!J(q)!DeepPart!1!1!1
DeepPart2(q) == P!1!J(q)!DeepPart2!1
DeepPart21(q) == P!1!J(q)!DeepPart2!1!1
Held(q) == P!1!J(q)!Held!1
Held1(q) == P!1!J(q)!Held!1!1!1
HeldE(q) == P!1!J(q)!Held!1!e
Bound(q, r) == P!1!J(q)!Bound!(r)!1!1
Bound1(q, r) == P!1!J(q)!Bound!(r)!1!1!1!1
BoundPart(q, r) == P!1!J(q)!BoundPart(r)!1
BoundPart2(q, r) == P!1!J(q)!BoundPart2(r)!1
Value(q) == P!1!J(q)!Value!1
ValueLabel(q) == P!1!J(q)!ValueLabel!lab
ValueC(q) == P!1!J(q)!ValueC!1
Index(q, r) == P!1!J(q)!Index!(r, 2)!1
Index2(q, r) == P!1!J(q)!Index!(1, r)
Indexed(q) == P!1!J(q)!Indexed!1
Indexed2(q) == P!1!J(q)!Indexed!1!2
Indexed21(q) == P!1!J(q)!Indexed!1!2!1
WithLambda(q) == P!1!J(q)!WithLambda!1
Arrow(q, r) == P!1!J(q)!Arrow!(r)!1
Rec(q, r) == P!1!J(q)!Rec(r)!1
Fun(q, r) == P!1!J(q)!Fun!(r)!1
Third(q) == Part(q)
====
