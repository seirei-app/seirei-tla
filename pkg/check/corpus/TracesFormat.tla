---- MODULE TracesFormat ----
\* The field `_format` of an ALIAS says how to print the others.
EXTENDS Naturals, Sequences, TLC
VARIABLES x, y
Init == x = 0 /\ y = <<>>
Next == x' = x + 1 /\ y' = Append(y, x)
Inv == x < 3
Al == [x |-> x, _format |-> "%s is %s;", d |-> <<x', y'>>]
Cut == x < 5
====
