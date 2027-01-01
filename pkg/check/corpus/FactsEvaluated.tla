---- MODULE FactsEvaluated ----
\* `TLCEval` of a fact that stands outside of every bound name. It keeps the value that it has first.
EXTENDS Integers, TLC
VARIABLE x

Init == x \in {0, 1}
Next == x < 4 /\ x' = x + 1 /\ PrintT(<<"next", x, TLCEval(TLCGet("level")), TLCEval(TLCGet("distinct")), TLCGet("distinct")>>)
Invariant == PrintT(<<"invariant", x, TLCEval(TLCGet("level")), TLCEval(TLCGet("generated")), TLCGet("generated")>>)
InitToo == x \in {0, 1} /\ PrintT(<<"init", TLCEval(TLCGet("level")), TLCEval(TLCGet("distinct"))>>)
Primed == x < 4 /\ x' = x + 1 /\ PrintT(<<"primed", x, TLCEval(TLCGet("level")'), TLCEval(TLCGet("level"))'>>)
Bounded == TLCEval(TLCGet("level")) < 3
Wrong == x # 3
Alias == [x |-> x, level |-> TLCEval(TLCGet("level"))]
====
