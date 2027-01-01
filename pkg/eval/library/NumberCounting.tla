---------------------------- MODULE NumberCounting ----------------------------
EXTENDS Integers, Combinatorics

E1 == factorial[0]
E2 == factorial[5]
E3 == [i \in 0..12 |-> factorial[i]]
E4 == factorial[13]
E5 == factorial[-1]
E6 == factorial["a"]
E7 == factorial
E8 == DOMAIN factorial
E9 == factorial[100]

E20 == choose(5, 2)
E21 == [n \in 0..7 |-> [k \in 0..8 |-> choose(n, k)]]
E22 == choose(0, 0)
E23 == choose(3, 4)
E24 == choose(0, 1)
E25 == choose(0, 2)
E26 == choose(1, 3)
E27 == choose(33, 16)
E28 == choose(34, 17)
E29 == choose(34, 3)
E30 == choose(61, 30)
E31 == choose(62, 31)
E32 == choose(62, 5)
E33 == choose(63, 5)
E34 == choose(65, 60)
E35 == choose(100, 50)
E36 == choose(70, 35)
E37 == choose(1000, 3)
E38 == choose(1000, 997)
E40 == choose(2147483647, 2147483646)
E41 == choose(2147483647, 2147483647)
E42 == choose(-1, 2)
E43 == choose(2, -1)
E44 == choose("a", 1)
E45 == choose(1, {})
E46 == choose({1, 2}, "b")
E47 == choose(40, 12)
E48 == choose(64, 62)
E49 == choose(200, 100)
E50 == choose(67, 33)
E51 == choose(68, 34)
E52 == choose(3, 2147483647)
E53 == choose(2147483647, 1)
===============================================================================
