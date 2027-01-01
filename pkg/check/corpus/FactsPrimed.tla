---- MODULE FactsPrimed ----
\* Facts under a prime, in the three places that see a step.
EXTENDS Integers, TLC
VARIABLE x

Show(t, now, next) == PrintT(<<t, x, x', now, next>>)
Level(t) == Show(t, TLCGet("level"), TLCGet("level")')
Counts(t) == Show(t, <<TLCGet("distinct"), TLCGet("generated"), TLCGet("queue"), TLCGet("diameter")>>,
                  <<TLCGet("distinct")', TLCGet("generated")', TLCGet("queue")', TLCGet("diameter")'>>)
Init == x \in {0, 1}
Move == x < 4 /\ (x' = x + 1 \/ x' = 0)
NextLevel == Move /\ Level("next")
NextCounts == Move /\ Counts("next")
NextBefore == TLCGet("level") < 4 /\ x < 4 /\ PrintT(<<"before", x, TLCGet("level")'>>) /\ x' = x + 1
ConstraintLevel == Level("action constraint")
ConstraintCounts == Counts("action constraint")
PropertyLevel == [][Level("property")]_x
PropertyCounts == [][Counts("property")]_x
Bounded == TLCGet("level") < 4
BoundedNext == TLCGet("level")' < 4
AliasLevel == [x |-> x, now |-> TLCGet("level"), next |-> TLCGet("level")']
Wrong == x # 3
====
