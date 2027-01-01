----------------------------- MODULE ShivizClock -----------------------------
EXTENDS Integers, Sequences, TLC, ShiViz
\* The configuration puts these two in the place of `_TETrace` and `_TEPosition`, as the Toolbox does.
Trace == <<[pc |-> [a |-> "x", b |-> "y"]], [pc |-> [a |-> "z", b |-> "y"]], [pc |-> [a |-> "z", b |-> "y"]], [pc |-> [a |-> "z", b |-> "w"]]>>
Position == 4
E1 == Host
E2 == Clock
E3 == _TETrace[_TEPosition]
E4 == _TEPosition
=============================================================================
