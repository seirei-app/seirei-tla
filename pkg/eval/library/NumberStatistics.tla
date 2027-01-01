--------------------------- MODULE NumberStatistics ---------------------------
EXTENDS Integers, TLC, Statistics

E1 == ChiSquare(<<10, 10>>, <<10, 10>>, "0.05")
E2 == ChiSquare(<<10, 10>>, <<20, 1>>, "0.05")
E3 == ChiSquare([i \in 1..6 |-> 100], <<90, 110, 95, 105, 101, 99>>, "0.05")
E4 == ChiSquare([i \in 1..6 |-> 100], <<60, 140, 95, 105, 101, 99>>, "0.01")
E5 == ChiSquare([a |-> 5, b |-> 5], [b |-> 4, a |-> 6], "0.05")
E6 == ChiSquare(("x" :> 3 @@ "y" :> 4), ("x" :> 3 @@ "y" :> 4), "0.5")
\* The statistic is 3.8 with one degree of freedom, where the limit for 0.05 is 3.8415.
E7 == ChiSquare(<<1000, 1000>>, <<1043, 957>>, "0.05")
E8 == ChiSquare(<<1000, 1000>>, <<1044, 956>>, "0.05")
\* The sums differ, so the expected counts are scaled.
E9 == ChiSquare(<<1, 1, 1>>, <<30, 40, 50>>, "0.05")
E10 == ChiSquare(<<1, 1, 1>>, <<30, 40, 50>>, "0.1")
E11 == ChiSquare([i \in 1..40 |-> 50], [i \in 1..40 |-> 30 + i], "0.05")
E12 == ChiSquare([i \in 1..40 |-> 50], [i \in 1..40 |-> 45 + (i % 11)], "0.05")
E13 == ChiSquare(<<0 + 1, 2>>, <<0, 0 + 3>>, "0.05")
E14 == ChiSquare(<<10, 10>>, <<11, 9>>, ".5")
E15 == ChiSquare(<<10, 10>>, <<11, 9>>, "1e-3")
E16 == ChiSquare(<<10, 10>>, <<11, 9>>, " 0.05 ")
E17 == ChiSquare(<<10, 10>>, <<11, 9>>, "0.05d")
E18 == ChiSquare(<<2147483647, 2147483647>>, <<2147483647, 1>>, "0.05")

E30 == ChiSquare(1, <<1>>, "0.05")
E31 == ChiSquare(<<1, 2>>, {1}, "0.05")
E32 == ChiSquare(<<1, 2>>, <<1, 2>>, 1)
E33 == ChiSquare(<<1>>, <<1>>, "0.05")
E34 == ChiSquare(<<>>, <<>>, "0.05")
E35 == ChiSquare(<<1, 2>>, <<1, 2, 3>>, "0.05")
E36 == ChiSquare(<<0, 2>>, <<1, 2>>, "0.05")
E37 == ChiSquare(<<1, -2>>, <<1, 2>>, "0.05")
E38 == ChiSquare(<<1, 2>>, <<1, -2>>, "0.05")
E39 == ChiSquare(<<1, 2>>, <<0, 0>>, "0.05")
E40 == ChiSquare(<<1, 2>>, <<1, 2>>, "0")
E41 == ChiSquare(<<1, 2>>, <<1, 2>>, "0.51")
E42 == ChiSquare(<<1, 2>>, <<1, 2>>, "-1")
E43 == ChiSquare(<<1, 2>>, <<1, 2>>, "x")
E44 == ChiSquare(<<1, 2>>, <<1, 2>>, "")
E45 == ChiSquare(<<1, 2>>, <<1, 2>>, "NaN")
E46 == ChiSquare(<<1, 2>>, <<1, 2>>, "Infinity")
E47 == ChiSquare(<<1, 2>>, <<1, 2>>, "1234567.891234")
E48 == ChiSquare(<<"a", 2>>, <<1, 2>>, "0.05")
E49 == ChiSquare(<<1, 2>>, <<{}, 2>>, "0.05")
E50 == ChiSquare(<<1>>, <<1>>, "7")
E51 == ChiSquare(<<1, 2>>, <<1>>, "0.05")
E52 == ChiSquare(<<1>>, <<1, 2>>, "0.05")
E53 == ChiSquare(<<-1234567, 2>>, <<1, 2>>, "0.05")
E54 == ChiSquare(<<1, 2>>, <<1, 2>>, "1e9")
E55 == ChiSquare(<<1, 2>>, <<1, 2>>, "  ")
E56 == ChiSquare(<<1, 2>>, <<1, 2>>, "0.0000001")
E57 == ChiSquare(<<1, 2>>, <<1, 2>>, "0.50004")
E58 == ChiSquare(<<1, 2>>, <<1, 2>>, "1.")
E59 == ChiSquare(<<1, 2>>, <<1, 2>>, "0.05 x")
E60 == ChiSquare(<<1, 2>>, <<1, -1234567>>, "0.05")
E61 == ChiSquare(Nat, <<1, 2>>, "0.05")
E62 == ChiSquare([i \in 1..2000 |-> 7], [i \in 1..2000 |-> 5 + (i % 5)], "0.05")
E63 == ChiSquare([i \in 1..2000 |-> 7], [i \in 1..2000 |-> 3 + (i % 9)], "0.05")
E64 == ChiSquare(<<1, 2>>, <<1, 2>>, "+.1e+0f")
E65 == ChiSquare(<<1, 2>>, <<1, 2>>, "-Infinity")
E66 == ChiSquare(<<1, 2>>, <<1, 2>>, "1e")
E67 == ChiSquare(<<1, 2>>, <<1, 2>>, ".")
E68 == ChiSquare(<<1, 2>>, <<1, 2>>, "-0.0001")
E69 == ChiSquare(<<1, 2>>, <<1, 2>>, "1_0")
E70 == ChiSquare(<<1, 2>>, <<1, 2>>, "-0")
\* Where the answer changes, for 1 to 30 degrees of freedom and several levels.
Shifted(d, x) == [i \in 1..d |-> CASE i = 1 -> 100 + x [] i = 2 -> 100 - x [] OTHER -> 100]
Accepted(d, alpha) == {x \in 0..99 : ChiSquare([i \in 1..d |-> 100], Shifted(d, x), alpha)}
E80 == [d \in 2..31 |-> Accepted(d, "0.05")]
E81 == [d \in 2..31 |-> Accepted(d, "0.5")]
E82 == [d \in 2..31 |-> Accepted(d, "1e-9")]
E83 == [d \in {2, 3, 50, 101, 400} |-> Accepted(d, "0.3")]
E84 == [x \in 1..60 |-> ChiSquare(<<x, 2 * x, 7>>, <<20, 30, 15>>, "0.01")]
===============================================================================
