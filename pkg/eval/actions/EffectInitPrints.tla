---- MODULE EffectInitPrints ----
(* An assertion ends the initial states after those before it. *)
EXTENDS Integers, TLC
VARIABLES x, y
Init == x \in 1..3 /\ PrintT(<<"x", x>>) /\ y \in {5, 6} /\ Assert(x < 2 \/ y < 6, <<x, y>>) /\ PrintT(y)
Next == UNCHANGED <<x, y>>
====
