---------------------------- MODULE GraphUndirected ----------------------------
EXTENDS Integers, TLC, UndirectedGraphs
CONSTANTS a, b, c

G == [node |-> {1, 2, 3, 4}, edge |-> {{1, 2}, {2, 3}}]
Loop == [node |-> 1..3, edge |-> {{3, 1}, {1, 2}, {2, 3}, {2}}]
Odd == [node |-> {2, 1, 3}, edge |-> {{1, 2}, {2, 9}, {}, {1, 2, 3}}]
Models == [node |-> {c, a, b}, edge |-> {{b, a}}]
Nothing == [node |-> {}, edge |-> {}]

E1 == <<IsUndirectedGraph(G), IsUndirectedGraph(Loop), IsUndirectedGraph(Odd), IsUndirectedGraph(Nothing)>>
E2 == <<IsLoopFreeUndirectedGraph(G), IsLoopFreeUndirectedGraph(Loop)>>
E3 == UndirectedSubgraph([node |-> {1, 2}, edge |-> {{1, 2}, {1}}])
E4 == <<1, 2, 3>> \in Path(G)
E5 == <<1, 3>> \in Path(G)
E6 == IsUndirectedGraph(7)

E20 == SimplePath(G)
E21 == SimplePath(Loop)
E22 == SimplePath(Odd)
E23 == SimplePath(Models)
E24 == SimplePath(Nothing)
E25 == SimplePath([node |-> {1, 2}, edge |-> SUBSET {1, 2}])
E26 == SimplePath([node |-> {1, 2}, edge |-> {1..2, 2..2, 2..1}])
E27 == SimplePath([node |-> {1, 2}, edge |-> {<<1, 2>>}])
E28 == SimplePath(5)
E29 == SimplePath([node |-> {1, 2}])
E30 == SimplePath([node |-> {1, 2}, edge |-> 7])
E31 == SimplePath([node |-> "a", edge |-> {}])
E32 == SimplePath([node |-> {1, 2}, edge |-> {{1, "a"}}])
E33 == SimplePath([node |-> {1, 2}, edge |-> {Nat}])
E34 == SimplePath([node |-> {1, 2}, edge |-> {{1, 1, 2}}])

E40 == AreConnectedIn(1, 3, G)
E41 == AreConnectedIn(3, 1, G)
E42 == AreConnectedIn(1, 4, G)
E43 == AreConnectedIn(4, 4, G)
E44 == AreConnectedIn(a, b, Models)
E45 == AreConnectedIn(a, c, Models)
E46 == AreConnectedIn(1, 2, 3)
E47 == AreConnectedIn(1, 2, [edge |-> {}])
E48 == AreConnectedIn(1, 2, [node |-> {1, 2}, edge |-> 0])

E60 == ConnectedComponents(G)
E61 == ConnectedComponents(Loop)
E62 == ConnectedComponents(Odd)
E63 == ConnectedComponents(Models)
E64 == ConnectedComponents(Nothing)
E65 == ConnectedComponents([node |-> 1..6, edge |-> {{6, 1}, {5, 2}, {2, 6}, {3, 4}}])
E66 == ConnectedComponents([node |-> {3, 1, 2}, edge |-> {}])
E67 == ConnectedComponents(<<1>>)
E68 == ConnectedComponents([node |-> {1}])
E69 == ConnectedComponents([node |-> Nat, edge |-> {}])
E70 == ConnectedComponents([node |-> {1}, edge |-> 1])
E71 == ConnectedComponents([node |-> {{1}, {2, 1}}, edge |-> {{{1}, {1, 2}}}])
E72 == ConnectedComponents([node |-> {1, 2}, edge |-> {{1, "a"}}])
E73 == ConnectedComponents([node |-> {1, 2}, edge |-> {{1, "a"}, {"b", 2}}])
E74 == ConnectedComponents([node |-> {1, "a"}, edge |-> {}])

E80 == <<IsStronglyConnected(G), IsStronglyConnected(Loop)>>
E81 == IsStronglyConnected(Nothing)
E82 == UndirectedGraphs({1, 2})
E83 == UndirectedGraphs({})
E84 == \A H \in UndirectedGraphs(1..3) :
         \A m, n \in 1..3 : AreConnectedIn(m, n, H) <=> \E S \in ConnectedComponents(H) : {m, n} \subseteq S
===============================================================================
