---- MODULE StatesInitNatInSet ----
\* `Nat` among other sets, which do not compare with it.
EXTENDS Naturals
VARIABLES x, y
Init == x \in {{1}, Nat, {3}} /\ y = 1
Next == UNCHANGED <<x, y>>
====
