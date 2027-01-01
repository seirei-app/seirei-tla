-------------------------- MODULE Arithmetic --------------------------
(* The operators that TLC overrides for Naturals and Integers.           *)
EXTENDS Integers

Boom == 1 \div 0
Most == 2147483647
Least == -2147483647 - 1

EAdd == 3 + 4
EAddLimit == 2147483646 + 1
EAddOverflow == Most + 1
EAddOverflowNegative == Least + -1
EAddString == 1 + "a"
EAddStringFirst == "a" + 1
EAddSet == {1} + {2}
EAddBoolean == TRUE + 1
EAddFailsFirst == Boom + "a"
EAddFailsSecond == "a" + Boom
EAddNat == Nat + 1

ESubtract == 3 - 4
ESubtractLimit == -2147483647 - 1
ESubtractOverflow == Least - 1
ESubtractOverflowPositive == Most - -1
ESubtractString == 1 - "a"

EMultiply == 6 * (-7)
EMultiplyLimit == 46340 * 46340
EMultiplyOverflow == 46341 * 46341
EMultiplyOverflowNegative == Least * (-1)
EMultiplyZero == 0 * Least
EMultiplyString == "a" * 2

EDivide == 7 \div 2
EDivideNegative == (-7) \div 2
EDivideExact == (-8) \div 2
EDivideByZero == 7 \div 0
EDivideByNegative == 7 \div (-2)
EDivideLeast == Least \div 1
EDivideString == 7 \div "a"
EModulo == 7 % 3
EModuloNegative == (-7) % 3
EModuloZero == 7 % 0
EModuloByNegative == 7 % (-3)
EModuloString == "a" % 2
EModuloLeast == Least % 2

EPower == 2 ^ 10
EPowerNegativeBase == (-2) ^ 3
EPowerZero == 5 ^ 0
EPowerZeroZero == 0 ^ 0
EPowerOfZero == 0 ^ 3
EPowerNegative == 2 ^ (-1)
EPowerLimit == 2 ^ 30
EPowerOverflow == 2 ^ 31
EPowerOverflowNegative == (-2) ^ 31
EPowerOverflowMore == (-2) ^ 32
EPowerOfOne == 1 ^ 1000
EPowerString == 2 ^ "a"

ENegate == -5
ENegateTwice == -(-5)
ENegateLeast == -Least
ENegateString == -"a"
ENegatePrecedence == -2 + 3
ENegatePower == -2 ^ 2
ENegateSet == -{1}

ELess == 1 < 2
ELessEqual == 2 < 2
ELessString == 1 < "a"
ELessStringFirst == "a" < 1
ELessBoth == "a" < {1}
ELessUnprintable == 3 \leq {"a", 1}
ELessUndecided == 1 \in {n \in 1..2 : 3 \leq {"a", n}}
ELessOrEqual == 2 <= 2
ELessOrEqualSpelling == 3 =< 2
ELessOrEqualString == "a" <= 1
ELessOrEqualSecond == 1 \leq TRUE
EGreater == 2 > 1
EGreaterTuple == <<1>> > 1
EGreaterSecond == 1 > <<1>>
EGreaterOrEqual == 1 >= 2
EGreaterOrEqualSpelling == 2 \geq 2
EGreaterOrEqualRecord == [a |-> 1] >= 1
EGreaterOrEqualSecond == 1 >= Nat
ELessNested == (1 < 2) < 3

ERange == 1..3
ERangeEmpty == 3..1
ERangeOne == 4..4
ERangeNegative == -2..1
ERangeString == 1.."a"
ERangeStringFirst == "a"..1
ERangeLimits == 2147483646..2147483647
ERangeLargeMember == 2000000000 \in 0..2147483647
ERangeLeastMember == Least \in Least..0

ENat == 5 \in Nat
ENatZero == 0 \in Nat
ENatNegative == -5 \in Nat
EInt == -5 \in Int
ENatSelf == Nat \in {Nat}
EPrecedence == 1 + 2 * 3 - 4
EPrecedenceRange == 1 + 1 .. 2 * 3
EPrecedenceCompare == 1 + 1 = 2 /\ 3 > 2
EMost == Most
ELeast == Least
=======================================================================
