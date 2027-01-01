---- MODULE SynonymsOfBuiltins ----
EXTENDS Naturals
A == ((1 =< 2) \land (1 <= 2)) \/ (1 \leq 2) \lor ~TRUE \/ \lnot TRUE \/ \neg TRUE
B == <<1 # 2, 1 /= 2, TRUE \equiv TRUE, TRUE <=> TRUE, 1 \geq 2, {} \cup {}, {} \union {}>>
C(S) == <<S \cap S, S \intersect S, 1 \in S, 1 \notin S, S \subseteq S, S \ S>>
====
