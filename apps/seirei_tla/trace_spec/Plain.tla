---- MODULE Plain ----
EXTENDS Integers, Sequences
VARIABLE x
Init == x = <<>>
Next == x' = Append(x, [a |-> Len(x), b |-> {"s \" \\ q", "t"}])
Short == Len(x) < 3
First == x # <<>>
====
