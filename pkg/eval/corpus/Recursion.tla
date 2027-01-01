-------------------------- MODULE Recursion --------------------------
(* RECURSIVE operators and functions, alone, in a LET and in pairs.     *)
EXTENDS Integers

Boom == 1 \div 0

RECURSIVE Sum(_)
Sum(n) == IF n = 0 THEN 0 ELSE n + Sum(n - 1)
RECURSIVE Even(_), Odd(_)
Even(n) == IF n = 0 THEN TRUE ELSE Odd(n - 1)
Odd(n) == IF n = 0 THEN FALSE ELSE Even(n - 1)
RECURSIVE Fibonacci(_)
Fibonacci(n) == IF n < 2 THEN n ELSE Fibonacci(n - 1) + Fibonacci(n - 2)
RECURSIVE Total(_)
Total(S) == IF S = {} THEN 0 ELSE LET x == CHOOSE x \in S : TRUE IN x + Total(S \ {x})
RECURSIVE Fold(_, _, _)
Fold(F(_, _), n, x) == IF n = 0 THEN x ELSE Fold(F, n - 1, F(x, n))
RECURSIVE Forever(_)
Forever(n) == 1 + Forever(n)
RECURSIVE Constant
Constant == IF FALSE THEN Constant ELSE 3
RECURSIVE Circle
Circle == 1 + Circle
RECURSIVE Lazily(_, _)
Lazily(n, x) == IF n = 0 THEN 0 ELSE Lazily(n - 1, Boom)
RECURSIVE Accumulate(_, _)
Accumulate(n, x) == IF n = 0 THEN x ELSE Accumulate(n - 1, x + n)
RECURSIVE Ackermann(_, _)
Ackermann(m, n) == IF m = 0 THEN n + 1 ELSE IF n = 0 THEN Ackermann(m - 1, 1) ELSE Ackermann(m - 1, Ackermann(m, n - 1))

Factorial[n \in Nat] == IF n = 0 THEN 1 ELSE n * Factorial[n - 1]
Small[n \in 0..5] == IF n = 0 THEN 1 ELSE n * Small[n - 1]
Gcd[a, b \in Nat] == IF b = 0 THEN a ELSE Gcd[b, a % b]
Outside[n \in 0..3] == Outside[n - 1]
Unending[n \in Nat] == Unending[n + 1]
Subsets[S \in SUBSET {1, 2, 3}] == IF S = {} THEN 0 ELSE LET x == CHOOSE x \in S : TRUE IN x + Subsets[S \ {x}]
Plain[n \in 1..3] == n
Pattern[<<a, b>> \in (0..3) \X (0..3)] == IF a = 0 THEN b ELSE Pattern[<<a - 1, b>>] + 1

ESum == Sum(10)
ESumLong == Sum(500)
ESumNegativeKind == Sum("a")
EEven == <<Even(10), Even(7), Odd(7)>>
EFibonacci == Fibonacci(12)
ETotal == Total({5, 6, 7})
EFold == Fold(LAMBDA x, y : x * 10 + y, 3, 0)
EFoldPlus == Fold(+, 5, 0)
EForever == Forever(0)
EConstant == Constant
ECircle == Circle
ELazily == Lazily(4, 1)
EAccumulate == Accumulate(200, 0)
EAckermann == Ackermann(2, 3)
EForeverNotReached == IF TRUE THEN 1 ELSE Forever(0)
EForeverArgument == LET Ignore(x) == 2 IN Ignore(Forever(0))
EForeverInSet == {1, Forever(0)}
EForeverQuantifier == \E x \in {1} : Forever(x) = 1

EFactorial == Factorial[5]
EFactorialPrint == [n \in 0..4 |-> Factorial[n]]
EFactorialOverflow == Factorial[13]
EFactorialOutside == Factorial[-1]
ESmall == Small
ESmallApply == Small[5]
ESmallOutside == Small[6]
EGcd == Gcd[48, 36]
EOutside == Outside[1]
EEndless == Unending[0]
ESubsets == Subsets[{1, 2, 3}]
EPlain == Plain
EPattern == Pattern[<<3, 2>>]
ESmallDomain == DOMAIN Small
ESmallEqual == Small = [n \in 0..5 |-> Factorial[n]]

ELetRecursive == LET RECURSIVE Down(_)
                     Down(n) == IF n = 0 THEN <<>> ELSE <<n, Down(n - 1)>>
                 IN Down(3)
ELetMutual == LET RECURSIVE A(_), B(_)
                  A(n) == IF n = 0 THEN "a" ELSE B(n - 1)
                  B(n) == IF n = 0 THEN "b" ELSE A(n - 1)
              IN <<A(3), A(4)>>
ELetFunction == LET f[n \in Nat] == IF n = 0 THEN 0 ELSE 2 + f[n - 1] IN f[21]
ELetFunctionSmall == LET f[n \in 0..3] == IF n = 0 THEN 0 ELSE 2 + f[n - 1] IN f
ELetFunctionCaptures == {LET f[n \in Nat] == IF n = 0 THEN x ELSE f[n - 1] + x IN f[2] : x \in 1..3}
ELetForever == LET RECURSIVE Loop(_)
                   Loop(x) == Loop(x)
               IN Loop(1)
ELetFunctionUnused == LET f[n \in Nat] == f[n] IN 5
EFunctionExcept == [Small EXCEPT ![0] = 9][1]
EFunctionExceptPrint == [Small EXCEPT ![0] = 9]
EFunctionInTwoPlaces == Small[2] + Small[3]
ERecursiveUnderLambda == Fold(LAMBDA x, y : x + Sum(y), 4, 0)
ERecursiveInFilter == {x \in 1..8 : Even(x)}
=======================================================================
