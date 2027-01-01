----------------------------- MODULE NumberDyadic -----------------------------
EXTENDS Integers, TLC, DyadicRationals

Frac(n, d) == [num |-> n, den |-> d]

E1 == Zero
E2 == One
E3 == Half(One)
E4 == Half(Half(One))
E5 == Half(Frac(4, 2))
E6 == Half(Frac(0, 4))
E7 == Half(Frac(-4, 2))
E8 == Half(Frac(3, 2))
E9 == Half([den |-> 2, num |-> 3])
E10 == Half(Frac(4, 1073741824))
E11 == Half(Zero)
E12 == Half([num |-> 2])
E13 == Half(5)
E14 == Half(Frac("a", 2))
E15 == Half(Frac(6, 0))
E16 == Half(Frac(0, 0))
E17 == Half([num |-> 2, den |-> 2, other |-> 7])
E18 == Half([num |-> 1, den |-> 2, other |-> 7])
E19 == Half(Frac(6, -2))

E30 == Add(Zero, One)
E31 == Add(One, Zero)
E32 == Add(One, One)
E33 == Add(Half(One), Half(One))
E34 == Add(Half(One), Half(Half(One)))
E35 == Add(Frac(1, 2), Frac(-1, 2))
E36 == Add(Frac(3, 8), Frac(1, 2))
E37 == Add(Zero, 5)
E38 == Add(Frac(1, 2), 5)
E39 == Add(Zero, Frac(6, 4))
E40 == Add(Frac(-3, 4), Frac(-1, 4))
E41 == Add(Frac(-2147483647 - 1, 1), Frac(0, 1))
E42 == Half(Frac(-2147483647 - 1, 0))
E43 == Half(Frac(-2147483647 - 1, 2))
E44 == Half(Frac(6, -1073741824))

E50 == IsDyadicRational(Zero)
E51 == IsDyadicRational(Frac(1, 8))
E52 == IsDyadicRational(Frac(1, 6))
E53 == IsDyadicRational(Frac(1, 0))
E54 == IsDyadicRational(Frac(1, -2))

E60 == PrettyPrint(Zero)
E61 == PrettyPrint(One)
E62 == PrettyPrint(Half(One))
E63 == PrettyPrint(Frac(-3, 4))
E64 == PrettyPrint(Frac(4, 2))
E65 == PrettyPrint(Add(Half(One), Half(One)))
===============================================================================
