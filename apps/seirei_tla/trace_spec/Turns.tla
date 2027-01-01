---- MODULE Turns ----
EXTENDS Naturals, FiniteSets
CONSTANTS Procs, none, Limit, Weight(_, _), Unused, Replaced
\* TLC shows the variables in this order.
VARIABLES last, step, turn

Init == step = 0 /\ turn \in Procs /\ last = none
Small == 3
Go(p) == step < Limit /\ step' = step + 1 /\ turn' = p /\ last' = turn
Next == \E p \in Procs \ {turn} : Go(p)
Short == step < Replaced
Shown == [turn |-> turn, twice |-> step * 2]
Partial == step' = step + 1 /\ turn' = turn
====
