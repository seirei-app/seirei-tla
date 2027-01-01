------------------------------ MODULE NumberBits ------------------------------
EXTENDS Integers, Bitwise

Max32 == 2147483647
Min32 == -2147483647 - 1

E1 == 12 & 10
E2 == 0 & 0
E3 == (-1) & 255
E4 == (-8) & (-3)
E5 == Min32 & Max32
E6 == <<5 & 0, 0 & 5, 7 & 7>>
E7 == "a" & 1
E8 == 1 & "a"
E9 == {[i \in 0..3 |-> i & j] : j \in 0..3}

E20 == 12 | 10
E21 == 0 | 0
E22 == (-8) | 3
E23 == Min32 | Max32
E24 == <<5 | 0, 0 | 5, 7 | 7>>
E25 == {1} | 1
E26 == 1 | TRUE
E27 == 3 | <<>>

E40 == 12 ^^ 10
E41 == 0 ^^ 0
E42 == (-1) ^^ 5
E43 == Min32 ^^ Max32
E44 == <<5 ^^ 0, 0 ^^ 5, 7 ^^ 7>>
E45 == "a" ^^ 1
E46 == 1 ^^ "a"

E60 == [i \in 1..9 |-> Not(i)]
E61 == Not(0)
E62 == Not(-1)
E63 == Not(-5)
E64 == Not(Max32)
E65 == Not(Min32)
E66 == Not(1073741824)
E67 == Not("a")
E68 == Not(1..3)

E80 == shiftR(20, 2)
E81 == shiftR(20, 0)
E82 == shiftR(0, 5)
E83 == shiftR(20, 31)
E84 == shiftR(20, 32)
E85 == shiftR(20, 33)
E86 == shiftR(20, -1)
E87 == shiftR(-1, 1)
E88 == shiftR(-1, 31)
E89 == shiftR(-1, 32)
E90 == shiftR(-8, 1)
E91 == shiftR(Max32, 30)
E92 == shiftR("a", 1)
E93 == shiftR(1, "a")
E94 == shiftR(1, 1 \div 0)
E95 == (6 & 3) | (8 ^^ 1)

\* `RECURSIVE` makes these visible, although their definitions are `LOCAL`. TLC ignores the last two operands.
E110 == And(6, 3, 0, 6)
E111 == Or(6, 3, 0, 6)
E112 == Xor(6, 3, 0, 6)
E113 == <<And(6, 3, 9, 0), Or(6, 3, 9, 0), Xor(6, 3, 9, 0)>>
E114 == NotR(5, 0, 5)
E115 == NotR(5, 1, 2)
E116 == And(6, 3, "a", 6)
E117 == Or(6, 3, 0, {})
E118 == Xor("a", 3, 0, 1)
===============================================================================
