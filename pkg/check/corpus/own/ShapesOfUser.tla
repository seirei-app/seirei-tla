---- MODULE ShapesOfUser ----
(* Modules of the user whose operators have names that TLC has in Java, but other numbers of parameters. *)
EXTENDS Integers, TLC, Bitwise, SequencesExt, FiniteSetsExt, Graphs

ASSUME PrintT(<<And(2, 3), And(1, 1)>>)
ASSUME PrintT(<<RemoveFirst, Contains(1)>>)
ASSUME PrintT(<<Quantify(1, 2, 3), FoldSet(1)>>)
ASSUME PrintT(IsStronglyConnected({1}, {}))

VARIABLE x
Init == x = And(3, 1)
Next == x' = And(x, 1)
====
