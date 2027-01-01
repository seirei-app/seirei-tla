---- MODULE RootArgument ----
\* The pinned checker cannot evaluate this: it primes the parameter p, whose argument is x + 1.
EXTENDS Naturals, TLC
VARIABLE x
Next1 == INSTANCE Inner WITH u <- x + 1, v <- x
Init == x \in 0..2
Next == UNCHANGED x
Inv == PrintT(ToString(<<"Argument", x, Next1!Argument>>))
====
