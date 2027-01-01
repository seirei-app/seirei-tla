---- MODULE RootComposed ----
\* The pinned checker keeps one x for u and v between the two actions, so it answers FALSE here.
EXTENDS Naturals, TLC
VARIABLE x
Same == INSTANCE Inner WITH u <- x, v <- x
Init == x \in 0..2
Next == UNCHANGED x
Inv == PrintT(ToString(<<"Composed", x, Same!Composed>>))
====
