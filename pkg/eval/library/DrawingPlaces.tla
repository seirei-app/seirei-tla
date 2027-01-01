----------------------------- MODULE DrawingPlaces -----------------------------
EXTENDS Integers, TLC, SVG

Min32 == -2147483647 - 1

E1 == NodeOfRingNetwork(10, 10, 5, 1, 4)
E2 == [n \in 1..12 |-> NodeOfRingNetwork(100, 100, 50, n, 12)]
\* Every node of many rings, where a cosine that is a little off would show.
E3 == [m \in 1..40 |-> [n \in 0..m |-> NodeOfRingNetwork(0, 0, 360360, n, m)]]
E4 == [m \in 1..60 |-> [n \in 0..m |-> NodeOfRingNetwork(7, -3, 10, n, m)]]
E5 == [r \in 1..100 |-> [n \in 0..12 |-> NodeOfRingNetwork(20, 20, r, n, 12)]]
E6 == NodeOfRingNetwork(1, 2, 3, 0, 0)
E7 == NodeOfRingNetwork(1, 2, 3, 1, 0)
E8 == NodeOfRingNetwork(2147483647, Min32, 10, 1, 8)
E9 == NodeOfRingNetwork(0, 0, -5, 1, -3)
E10 == NodeOfRingNetwork(0, 0, 2147483647, 2147483647, 7)
E11 == NodeOfRingNetwork("a", 0, 1, 1, 1)
E12 == NodeOfRingNetwork(0, 0, 1, 1, "a")

E20 == PointOnLine([x |-> 0, y |-> 0], [x |-> 10, y |-> 20], 2)
E21 == PointOnLine([y |-> 5, x |-> 1], [x |-> 10, y |-> -20, z |-> 1], 3)
E22 == PointOnLine([x |-> -5, y |-> 5], [x |-> 2, y |-> -2], 2)
E23 == PointOnLine([x |-> 0, y |-> 0], [x |-> 10, y |-> -20], 0)
E24 == PointOnLine([x |-> 1, y |-> 1], [x |-> 1, y |-> 1], 0)
E25 == PointOnLine([x |-> 0, y |-> 0], [x |-> 10, y |-> 20], -3)
E30 == PointOnLine(1, [x |-> 10, y |-> 20], 1)
E31 == PointOnLine([x |-> 1, y |-> 1], ("x" :> 1 @@ "y" :> 2), 1)
E32 == PointOnLine([x |-> 1, y |-> 1], [x |-> 1, y |-> 1], "a")
E33 == PointOnLine([x |-> 1], [x |-> 1, y |-> 1], 1)
E34 == PointOnLine([x |-> 1, y |-> 1], [y |-> 1], 1)
E35 == PointOnLine([x |-> "a", y |-> 1], [y |-> 1], 1)
E36 == PointOnLine([x |-> 1, y |-> 1], [x |-> 1, y |-> {}], 1)
===============================================================================
