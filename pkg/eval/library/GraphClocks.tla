------------------------------ MODULE GraphClocks ------------------------------
EXTENDS Integers, Sequences, TLC, VectorClocks

Node(e) == e.node
Clock(e) == e.vc
Domain(vc) == DOMAIN vc
Sorted(log) == CausalOrder(log, Clock, Node, Domain)

\* Every event of these logs depends on the one before, so there is one causal order.
A1 == [node |-> "a", vc |-> [a |-> 1, b |-> 0]]
B1 == [node |-> "b", vc |-> [a |-> 1, b |-> 1]]
B2 == [node |-> "b", vc |-> [a |-> 1, b |-> 2]]
A2 == [node |-> "a", vc |-> [a |-> 2, b |-> 2]]

\* Only the order of the first two is free.
C1 == [node |-> 1, vc |-> <<1, 0, 0>>]
C2 == [node |-> 2, vc |-> <<0, 1, 0>>]
C3 == [node |-> 3, vc |-> <<1, 1, 1>>]
C4 == [node |-> 3, vc |-> <<1, 1, 2>>]
C5 == [node |-> 1, vc |-> <<2, 1, 2>>]

E1 == Sorted(<<A1, B1, B2, A2>>)
E2 == Sorted(<<A2, B2, B1, A1>>)
E3 == Sorted(<<B1, A2, A1, B2>>)
E4 == Sorted(<<>>)
E5 == Sorted(<<A1>>)
E6 == Sorted(<<C5, C4, C3, C2, C1>>)[3]
E7 == {Sorted(<<C5, C4, C3, C2, C1>>)[i] : i \in 1..2}
E8 == IsCausalOrder(Sorted(<<C5, C4, C3, C2, C1>>), Clock)
E9 == SubSeq(Sorted(<<C5, C4, C3, C2, C1>>), 3, 5)
E10 == IsCausalOrder(<<A1, B1, B2, A2>>, Clock)
E11 == IsCausalOrder(<<B1, A1, B2, A2>>, Clock)
E12 == IsCausalOrder(<<>>, Clock)
\* The domain of a clock grows.
E13 == Sorted(<<[node |-> "b", vc |-> [a |-> 1, b |-> 1]], [node |-> "a", vc |-> [a |-> 1]]>>)
E14 == IsCausalOrder(<<[node |-> "a", vc |-> [a |-> 1]], [node |-> "b", vc |-> [a |-> 1, b |-> 1]]>>, Clock)
\* Two events of a node with the same time keep their order.
E15 == Sorted(<<[node |-> 1, vc |-> <<1>>, id |-> 1], [node |-> 1, vc |-> <<1>>, id |-> 2]>>)
E16 == CausalOrder(<<A2, B2, B1, A1>>, LAMBDA e : e.vc, LAMBDA e : e.node, LAMBDA vc : {"a", "b"})
\* Without the dependencies in the domain only the order of each node is left.
E17 == CausalOrder(<<A2, A1>>, Clock, Node, LAMBDA vc : {})
\* The node is outside of its own clock.
E18 == Sorted(<<[node |-> "c", vc |-> [a |-> 0]], [node |-> "a", vc |-> [a |-> 1]]>>)[1].node \in {"a", "c"}
E19 == CausalOrder(<<<<2, 1>>, <<1, 1>>>>, LAMBDA e : (1 :> e[1]), LAMBDA e : e[2], Domain)
E20 == CausalOrder(<<A1, B1>>, Clock, Node, LAMBDA vc : {"a"} \cup {"a"})

E30 == Sorted(1)
E31 == Sorted([i \in {1} |-> A1])
E32 == Sorted([i \in 1..1 |-> A1])
E33 == Sorted(<<[node |-> "a"]>>)
E34 == Sorted(<<[node |-> "a", vc |-> 1]>>)
E35 == Sorted(<<[node |-> 1, vc |-> [a |-> 1]]>>)
E36 == CausalOrder(<<A1>>, Clock, Node, LAMBDA vc : 0 + 1)
E37 == CausalOrder(<<A1>>, Clock, Node, LAMBDA vc : Nat)
\* A dependency on a node or an event that the log does not have.
E38 == Sorted(<<B1>>)
E39 == Sorted(<<A1, [node |-> "b", vc |-> [a |-> 2, b |-> 1]]>>)
E40 == Sorted(<<[node |-> "a", vc |-> [a |-> "x"]]>>)
E41 == Sorted(<<[node |-> "a", vc |-> [a |-> "x"]], [node |-> "a", vc |-> [a |-> 1]]>>)
E42 == Sorted(<<[node |-> "c", vc |-> [a |-> 1]], [node |-> "c", vc |-> [a |-> 1]]>>)
E43 == CausalOrder(<<A1>>, Clock, Node, LAMBDA vc : {"z"})
E44 == Sorted(<<[node |-> "a", vc |-> [a |-> 1, b |-> "x"]], B1>>)
===============================================================================
