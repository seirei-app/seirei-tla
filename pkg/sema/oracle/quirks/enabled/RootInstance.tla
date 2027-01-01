---- MODULE RootInstance ----
EXTENDS Naturals, TLC
VARIABLES x, y
Apart == INSTANCE Inner WITH u <- x, v <- y
Same == INSTANCE Inner WITH u <- x, v <- x
Next1 == INSTANCE Inner WITH u <- x + 1, v <- x
Init == x \in 0..2 /\ y = 0
Next == UNCHANGED <<x, y>>
Inv == /\ PrintT(ToString(<<"Apart", x, Apart!All, Apart!Argument, Apart!Composed>>))
       /\ PrintT(ToString(<<"Same", x, Same!All, Same!Argument>>))
       /\ PrintT(ToString(<<"Next1", x, Next1!All>>))
====
