----------------------------- MODULE GraphClosure -----------------------------
EXTENDS Integers, Sequences, TLC, TransitiveClosure
CONSTANTS a, b, c

E1 == Warshall({<<1, 2>>, <<2, 3>>})
E2 == Warshall({<<3, 1>>, <<1, 2>>, <<2, 3>>})
E3 == Warshall({})
E4 == Warshall({<<1, 1>>})
E5 == Warshall({<<b, a>>, <<a, c>>, <<c, b>>})
E6 == Warshall({<<2, 1>>, <<2, 1>>, <<1, 5>>})
E7 == Warshall((1..2) \X (2..3))
E8 == Warshall({[i \in 1..2 |-> i], [i \in {2, 1} |-> i + 1]})
E9 == Warshall({<<4, 3>>, <<3, 2>>, <<2, 1>>, <<9, 8>>})
E10 == Warshall({x \in (1..3) \X (1..3) : x[1] < x[2]})
E11 == Warshall({<<"b", "a">>, <<"a", "c">>})
E20 == Warshall(1)
E21 == Warshall(<<1, 2>>)
E22 == Warshall(Nat)
E23 == Warshall({1})
E24 == Warshall({<<1, 2>>, <<1>>})
E25 == Warshall({<<1, 2, 3>>})
E26 == Warshall({<<1, "a">>, <<"a", 2>>})
E27 == Warshall(1..2)
E28 == Warshall(Seq({}))
E29 == Warshall({"ab"})
===============================================================================
