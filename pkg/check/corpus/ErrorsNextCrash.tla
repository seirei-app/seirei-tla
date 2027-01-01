---------------------------- MODULE ErrorsNextCrash ----------------------------
(* Operators that stop with a Java error in TLC. Only a null pointer gives the status 255. *)
EXTENDS Integers, Sequences, SequencesExt, FiniteSetsExt, DyadicRationals, VectorClocks, Statistics

Drawing == INSTANCE SVG

VARIABLE n

Init == n = 0

Prefix == n' = IF IsPrefix(n, <<1>>) THEN 1 ELSE 2
Sequence == n' = IF SetToSeq(n) = <<>> THEN 1 ELSE 2
Fold == n' = IF FoldSet(LAMBDA a, b : a, 0, n) = 0 THEN 1 ELSE 2
Dyadic == n' = IF Half([num |-> n, den |-> n]) = 1 THEN 1 ELSE 2
Order == n' = IF CausalOrder(n, LAMBDA a : a, LAMBDA a : a, LAMBDA a : a) = <<>> THEN 1 ELSE 2
Statistics == n' = IF ChiSquare([a |-> "1", b |-> 2], [a |-> 1, b |-> 2], "0.1") THEN 1 ELSE 2
Point == n' = IF Drawing!PointOnLine([x |-> 1], [x |-> 1, y |-> 2], n) = 1 THEN 1 ELSE 2
================================================================================
