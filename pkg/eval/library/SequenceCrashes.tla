--------------------------- MODULE SequenceCrashes ---------------------------
(* What a membership test reports when an operator that TLC has in Java stops with a Java error. *)
EXTENDS Integers, Sequences, SequencesExt, FiniteSetsExt, DyadicRationals, VectorClocks, Statistics, SVG, Bitwise

E1 == 1 \in {x \in {1, 2} : IsPrefix(x, <<1>>)}
E2 == 1 \in {x \in {1, 2} : SetToSeq(x) = <<>>}
E3 == 1 \in {x \in {1, 2} : FoldSet(LAMBDA a, b : a, 0, x) = 0}
E4 == 0 \in {x \in {0} : Half([num |-> x, den |-> x]) = 1}
E5 == 1 \in {x \in {1, 2} : CausalOrder(x, LAMBDA a : a, LAMBDA a : a, LAMBDA a : a) = <<>>}
E6 == 1 \in {x \in {1, 2} : ChiSquare([a |-> "1", b |-> 2], [a |-> 1, b |-> 2], "0.1")}
E7 == 1 \in {x \in {1, 2} : PointOnLine([x |-> 1], [x |-> 1, y |-> 2], x) = 1}
E8 == 1 \in {x \in {1, 2} : ("a" & 1) = x}
E9 == 1 \in {x \in {1, 2} : SVGElemToString(x) = ""}
=============================================================================
