-------------------------- MODULE Operators --------------------------
(* LET, LAMBDA, operators as arguments, built-in and overridden         *)
(* operators as arguments, and what is evaluated only when needed.      *)
EXTENDS Integers

Boom == 1 \div 0
Twice(F(_), x) == F(F(x))
Apply(F(_, _), x, y) == F(x, y)
Constant(F(_)) == 5
Ignore(x) == 5
First(x, y) == x
Double(x) == x + x
Both(F(_), G(_), x) == <<F(x), G(x)>>
Compose(F(_), G(_), x) == F(G(x))
a ++ b == a * 10 + b
Value == 7
Higher(H(_, _), x) == H(x, x)

ECall == Double(4)
ECallNested == Double(Double(4))
ECallInfix == 1 ++ 2
ECallInfixPrefixForm == ++(1, 2)
EUnusedFails == Ignore(Boom)
EUnusedFailsSecond == First(1, Boom)
EUsedFails == First(Boom, 1)
EUnusedInBranch == LET F(c, x) == IF c THEN x ELSE 0 IN F(FALSE, Boom)
EUnusedOperator == Constant(LAMBDA x : Boom)
EUsedTwice == LET F(x) == x + x IN F(CHOOSE y \in 1..3 : y > 2)
EArgumentIsParameter == LET F(x) == Ignore(x) IN F(Boom)
EArgumentIsParameterUsed == LET F(x) == Double(x) IN F(Boom)

ELambda == Twice(LAMBDA x : x * 3, 2)
ELambdaTwo == Apply(LAMBDA x, y : x - y, 10, 4)
ELambdaCaptures == LET n == 5 IN Twice(LAMBDA x : x + n, 1)
ELambdaInLambda == Twice(LAMBDA x : Twice(LAMBDA y : y + x, x), 1)
ELambdaShadowFree == {Twice(LAMBDA y : y + x, 0) : x \in 1..3}
ELambdaFails == Twice(LAMBDA x : 1 \div x, 0)
ELambdaNotBoolean == Apply(LAMBDA x, y : x /\ y, 1, 2)
EOperatorArgument == Twice(Double, 3)
EOperatorArgumentBoth == Both(Double, LAMBDA x : x, 3)
EOperatorCompose == Compose(Double, Double, 3)
EOperatorParameterPassed == LET G(F(_)) == Twice(F, 1) IN G(Double)
EInfixUserArgument == Apply(++, 3, 4)
ELetOperatorArgument == LET Inc(x) == x + 1 IN Twice(Inc, 1)
EHigherLambda == Higher(LAMBDA x, y : <<x, y>>, 1)

EPlusArgument == Apply(+, 3, 4)
EMinusArgument == Apply(-, 3, 4)
ETimesArgument == Apply( *, 3, 4)
EDivArgument == Apply(\div, 7, 2)
EDivArgumentZero == Apply(\div, 7, 0)
EModArgument == Apply(%, 7, 2)
EPowerArgument == Apply(^, 2, 5)
ERangeArgument == Apply(.., 2, 5)
ELessArgument == Apply(<, 2, 5)
ELeqArgument == Apply(<=, 2, 5)
EGreaterArgument == Apply(>, 2, 5)
EGeqArgument == Apply(\geq, 2, 5)
ENegativeArgument == Twice(-., 5)
EPlusArgumentString == Apply(+, 3, "a")
ELessArgumentString == Apply(<, 3, "a")

EAndArgument == Apply(/\, TRUE, FALSE)
EAndArgumentStops == Apply(/\, FALSE, Boom)
EAndArgumentNumber == Apply(/\, 1, FALSE)
EOrArgument == Apply(\/, FALSE, TRUE)
EOrArgumentStops == Apply(\/, TRUE, Boom)
EOrArgumentNumber == Apply(\/, FALSE, 3)
EImpliesArgument == Apply(=>, TRUE, FALSE)
EImpliesArgumentNumber == Apply(=>, 1, FALSE)
EEquivArgument == Apply(<=>, TRUE, FALSE)
EEquivArgumentNumber == Apply(<=>, TRUE, 1)
ENotArgument == Twice(~, TRUE)
ENotArgumentNumber == Twice(~, 1)
EEqualArgument == Apply(=, 1, 1)
EEqualArgumentKinds == Apply(=, 1, "a")
ENotEqualArgument == Apply(#, 1, 1)
EInArgument == Apply(\in, 1, {1})
ENotInArgument == Apply(\notin, 1, {1})
ESubsetArgument == Apply(\subseteq, {1}, {1, 2})
ESubsetArgumentNumber == Apply(\subseteq, 1, {1, 2})
ECupArgument == Apply(\cup, {1}, {2})
ECapArgument == Apply(\cap, {1}, {2})
EDiffArgument == Apply(\, {1, 2}, {2})
EPowerSetArgument == Constant(SUBSET) + 1
EPowerSetArgumentUsed == Twice(SUBSET, {1})
EUnionArgument == Twice(UNION, {{{1}}, {{2}}})
EDomainArgument == Both(DOMAIN, LAMBDA x : x[1], <<5>>)
EDomainArgumentNumber == Both(DOMAIN, LAMBDA x : x, 5)

ELet == LET x == 1 y == x + 1 IN y * 10
ELetUnusedFails == LET x == Boom IN 1
ELetUsedFails == LET x == Boom IN x
ELetUnusedInBranch == LET x == Boom IN IF FALSE THEN x ELSE 2
ELetNested == LET x == 1 IN LET y == x + 1 IN LET z == x + y IN <<x, y, z>>
ELetOperator == LET F(x) == x * 2 G(x) == F(x) + 1 IN G(5)
ELetOperatorTwo == LET F(x, y) == x - y IN F(5, 3)
ELetInfix == LET x -- y == x * y IN 4 -- 5
ELetFunction == LET f[x \in 1..3] == x * 2 IN f
ELetInMap == {LET y == x * x IN y + 1 : x \in 1..3}
ELetUsedTwice == LET x == CHOOSE y \in 1..9 : y * y = 49 IN x + x
ELetInArgument == Double(LET x == 3 IN x)
ELetOperatorCaptures == {LET F(y) == x + y IN F(10) : x \in 1..3}
ELetShadowFree == LET F(x) == LET G(y) == x + y IN G(1) IN F(2) + F(3)
ELetQuantifier == LET P(x) == \E y \in 1..3 : y = x IN <<P(3), P(4)>>

EConstantDefinition == Value + Value
EParenthesized == ((((1))))
EBooleanOperator == LET Is(x) == x = 1 IN Is(1) /\ ~Is(2)
EBooleanOperatorKind == LET Is(x) == x = 1 IN Is("a")
ENumeralBinary == \b101
ENumeralOctal == \o17
ENumeralHexadecimal == \hFf
ENumeralLeadingZero == 007
EString == "a b"
EStringEscapes == "q\"b\\s\tt\nn\rr\ff"
EStringEmpty == ""
=======================================================================
