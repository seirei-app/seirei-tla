----------------------------- MODULE GraphDrawing -----------------------------
EXTENDS Integers, Sequences, TLC, GraphViz

G == [node |-> {1, 2, 3}, edge |-> {<<1, 2>>, <<2, 3>>}]

E1 == DotDiGraph(G, LAMBDA v : ToString(v), LAMBDA e : ToString(e[1]))
E2 == DotDiGraph(G, LAMBDA v : v, LAMBDA e : e)
E3 == DotDiGraph([node |-> {}, edge |-> {}], LAMBDA v : v, LAMBDA e : e)
E4 == DotDiGraph([edge |-> {}, node |-> {"b", "a", ""}], LAMBDA v : v, LAMBDA e : e)
E5 == DotDiGraph([node |-> {<<1, "a">>, <<2>>}, edge |-> {<<<<2>>, <<1, "a">>>>}], Len, Head)
E6 == DotDiGraph([node |-> {[a |-> 1], [b |-> 2, a |-> 1]}, edge |-> {}], LAMBDA v : DOMAIN v, LAMBDA e : e)
E7 == DotDiGraph([node |-> SUBSET {1, 2}, edge |-> {}], LAMBDA v : v, LAMBDA e : e)
E8 == DotDiGraph([node |-> 1..2, edge |-> (1..2) \X (1..2)], LAMBDA v : TRUE, LAMBDA e : e[1] + e[2])
E9 == DotDiGraph([node |-> {1}, edge |-> {[i \in 1..2 |-> i], [i \in 1..3 |-> i + 1]}], LAMBDA v : "\"q" \o "\"", LAMBDA e : e[2])
E10 == DotDiGraph([node |-> {1, 1, 2}, edge |-> {<<7, 8>>, <<7, 8>>}], LAMBDA v : "100" \o "%s", LAMBDA e : "" \o "")
E11 == DotDiGraph([node |-> {[i \in 2..3 |-> i]}, edge |-> {}], LAMBDA v : v, LAMBDA e : e)

E20 == DotDiGraph(1, LAMBDA v : v, LAMBDA e : e)
E21 == DotDiGraph(<<>>, LAMBDA v : v, LAMBDA e : e)
E22 == DotDiGraph(("node" :> {} @@ "edge" :> {}), LAMBDA v : v, LAMBDA e : e)
E23 == DotDiGraph([node |-> {}], LAMBDA v : v, LAMBDA e : e)
E24 == DotDiGraph([edge |-> {}], LAMBDA v : v, LAMBDA e : e)
E25 == DotDiGraph([node |-> 1, edge |-> {}], LAMBDA v : v, LAMBDA e : e)
E26 == DotDiGraph([node |-> {}, edge |-> Nat], LAMBDA v : v, LAMBDA e : e)
E27 == DotDiGraph([node |-> {}, edge |-> {1}], LAMBDA v : v, LAMBDA e : e)
E28 == DotDiGraph([node |-> {}, edge |-> {<<1>>}], LAMBDA v : v, LAMBDA e : e)
E29 == DotDiGraph([node |-> {1}, edge |-> {}], LAMBDA v : v.a, LAMBDA e : e)
E30 == DotDiGraph([node |-> {1, "a"}, edge |-> {}], LAMBDA v : v, LAMBDA e : e)
===============================================================================
