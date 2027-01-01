----------------------------- MODULE GraphDirected -----------------------------
EXTENDS Integers, TLC, Graphs
CONSTANTS a, b, c

G == [node |-> {1, 2, 3}, edge |-> {<<1, 2>>, <<2, 3>>}]
Loop == [node |-> {1, 2, 3}, edge |-> {<<3, 1>>, <<1, 2>>, <<2, 3>>, <<2, 2>>}]
Diamond == [edge |-> {<<4, 2>>, <<2, 1>>, <<3, 1>>, <<4, 3>>}, node |-> 1..4]
\* An edge to a node that is none, and things that are no edges.
Odd == [node |-> {2, 1}, edge |-> {<<1, 2>>, <<2, 9>>, <<1>>, <<1, 2, 1>>}]
Models == [node |-> {c, a, b}, edge |-> {<<b, a>>, <<a, c>>}]
Nothing == [node |-> {}, edge |-> {}]

E1 == IsDirectedGraph(G)
E2 == IsDirectedGraph(Odd)
E3 == IsDirectedGraph([node |-> {1}, edge |-> {}, other |-> 1])
E4 == IsDirectedGraph(1)
E5 == DirectedSubgraph([node |-> {1, 2}, edge |-> {<<1, 2>>}])
E6 == Transpose(G)
E7 == IsUndirectedGraph(G)
E8 == IsUndirectedGraph(GraphUnion(G, Transpose(G)))
E9 == UndirectedSubgraph([node |-> {1, 2}, edge |-> {<<1, 2>>, <<2, 1>>}])
E10 == <<1, 2, 3>> \in Path(G)
E11 == <<1, 3>> \in Path(G)
E12 == <<>> \in Path(G)

E20 == SimplePath(G)
E21 == SimplePath(Loop)
E22 == SimplePath(Diamond)
E23 == SimplePath(Odd)
E24 == SimplePath(Models)
E25 == SimplePath(Nothing)
E26 == SimplePath([node |-> SUBSET {1}, edge |-> SUBSET {1} \X SUBSET {1}])
E27 == SimplePath([node |-> {"y", "x"}, edge |-> {[i \in 1..2 |-> "x"], [i \in {2, 1} |-> IF i = 1 THEN "y" ELSE "x"]}])
E28 == SimplePath(("node" :> {1, 2} @@ "edge" :> {<<1, 2>>}))
E29 == SimplePath([k \in {"node", "edge"} |-> IF k = "node" THEN {1, 2} ELSE {<<2, 1>>}])
E30 == SimplePath([node |-> {1, 2}, edge |-> {<<1, 2>>, <<1, 2>>}, other |-> 3])
E31 == SimplePath(1)
E32 == SimplePath(<<1, 2>>)
E33 == SimplePath(<<>>)
E34 == SimplePath([node |-> {1}])
E35 == SimplePath([edge |-> {1}])
E36 == SimplePath([node |-> 1, edge |-> {}])
E37 == SimplePath([node |-> {1}, edge |-> 1])
E38 == SimplePath([node |-> Nat, edge |-> {}])
E39 == SimplePath([node |-> {1}, edge |-> {5}])
E40 == SimplePath([node |-> {1}, edge |-> {<<1, "a">>}])
E41 == SimplePath([node |-> {1, "a"}, edge |-> {}])
E42 == SimplePath([node |-> {1}, edge |-> {"ab"}])
E43 == SimplePath([node |-> {1}, edge |-> {<<1, 1>>, 1}])
E44 == SimplePath([node |-> {<<1, 2>>, <<1>>}, edge |-> {<<<<1>>, <<1, 2>>>>}])
E45 == SimplePath([node |-> {[x |-> 1, y |-> 2], [y |-> 1, x |-> 2]}, edge |-> {<<[x |-> 1, y |-> 2], [x |-> 2, y |-> 1]>>}])
E46 == LET N == {2, 1}
           H == [node |-> N, edge |-> {<<2, 1>>, <<1, 2>>}]
       IN  <<SimplePath(H), N, H>>
E47 == SimplePath({})

E60 == AreConnectedIn(1, 3, G)
E61 == AreConnectedIn(3, 1, G)
E62 == AreConnectedIn(1, 1, G)
E63 == AreConnectedIn(9, 9, G)
E64 == AreConnectedIn(2, 9, Odd)
E65 == AreConnectedIn(b, c, Models)
E66 == AreConnectedIn(c, b, Models)
E67 == AreConnectedIn(1, "x", Nothing)
E68 == AreConnectedIn(1, "x", G)
E69 == AreConnectedIn(1, 2, 3)
E70 == AreConnectedIn(1, 2, [node |-> {1, 2}])
E71 == AreConnectedIn(1, 2, [node |-> 5, edge |-> {}])
E72 == AreConnectedIn(1, 2, [node |-> {1, 2}, edge |-> Int])
E73 == AreConnectedIn(4, 1, Diamond)
E74 == AreConnectedIn(1, 4, Diamond)
E75 == AreConnectedIn(1, 1, [node |-> {1}, edge |-> {3}])

E80 == IsStronglyConnected(G)
E81 == IsStronglyConnected(Loop)
E82 == IsStronglyConnected(Nothing)
E83 == IsStronglyConnected([node |-> {1}, edge |-> {}])
E84 == IsStronglyConnected(Transpose(Loop))
E85 == IsStronglyConnected("a")
E86 == IsStronglyConnected([node |-> {1, 2}, edge |-> TRUE])
E87 == IsStronglyConnected([node |-> {1, 2}, edge |-> {<<1, 2>>}])
E88 == IsStronglyConnected([node |-> {1, 2}, edge |-> {<<2, 1>>}])

E100 == ConnectionsIn(G)
E101 == ConnectionsIn(Nothing)
E102 == ConnectionsIn(Loop)[3, 2]
E103 == IsTreeWithRoot(G, 3)
E104 == IsTreeWithRoot(G, 1)
E105 == IsTreeWithRoot(Diamond, 1)
E106 == GraphUnion(G, [node |-> {3, 0}, edge |-> {<<3, 0>>}])
E107 == IsBipartiteWithPartitions(G, {1, 3}, {2})
E108 == IsBipartiteWithPartitions(G, {1}, {2, 3})
E109 == <<HasCycle(G), HasCycle(Loop), HasCycle(Diamond), HasCycle(Nothing)>>
E110 == <<IsDag(G), IsDag(Loop), IsDag(Diamond), IsDag(Nothing)>>
E111 == Successors(Diamond, 4)
E112 == AllSuccessors(Diamond, {4, 2})
E113 == Predecessors(Diamond, 1)
E114 == AllPredecessors(Diamond, {1, 2})
E115 == Ancestors(Diamond, 1)
E116 == Descendants(Diamond, 4)
E117 == Descendants(Diamond, 1)
E118 == <<InDegree(Diamond, 1), OutDegree(Diamond, 1), InDegree(Diamond, 4), OutDegree(Diamond, 4)>>
E119 == <<Roots(Diamond), Leaves(Diamond), Roots(Loop), Leaves(Loop)>>
E120 == EmptyGraph
E121 == Graphs({1, 2})
E122 == Graphs({})
E123 == Graphs({a})
E124 == Successors(G, "a")
E125 == \A H \in Graphs(1..3) : IsStronglyConnected(H) <=> \A m, n \in 1..3 : ConnectionsIn(H)[m, n]
E126 == \A H \in Graphs(1..3) : \A m, n \in 1..3 : AreConnectedIn(m, n, H) <=> ConnectionsIn(H)[m, n]
===============================================================================
