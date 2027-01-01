----------------------------- MODULE ExtOperators -----------------------------
EXTENDS Integers, Sequences, FiniteSets, Bags, TLC, TLCExt
CONSTANTS m, T_a
VARIABLES x, y

Value_x == 5
Value_y == <<1, 2>>
Init == /\ x = Value_x
        /\ y = Value_y

Counted(v) == IF TLCSet(7, TLCGetOrDefault(7, 0) + 1) THEN v ELSE v
Replaced == "text"
Instead == "other"
Plain == [b |-> 2, a |-> 1]
OfState == x + 1
OfStep == x' = 1
Prints == PrintT("evaluated") /\ 1 = 1
One(a) == a
Two(a, Op(_, _)) == Op(a, a)
Fails == 1 \div 0
Silent(e) == AssertError("The second argument of \\div is 0.", e)

\* AssertError
E1 == AssertError("The second argument of \\div is 0.", 1 \div 0)
E2 == AssertError("something else", 1 \div 0)
E3 == AssertError("", 1)
E4 == AssertError("The second argument of \\div is 0.", 1)
E5 == AssertError("" \o "a", 1)
E6 == AssertError(1, 1 \div 0)
E7 == AssertError(Replaced, 1 \div 0)
E8 == AssertError("Attempted to check equality of integer 1 with non-integer:\n\"a\"", 1 = "a")
E9 == AssertError("The argument of Len should be a sequence, but instead it is:\n1", Len(1))
E10 == AssertError("Attempted to apply Head to the empty sequence.", Head(<<>>))
E11 == AssertError("Attempted to compare string \"a\" with non-string:\n1", Cardinality({1, "a"}))
E12 == AssertError("Attempted to compare string \"a\" with non-string:\n1", {1, "a"} = {2})
E13 == AssertError("The first argument of Assert evaluated to FALSE; the second argument was:\n\"no\"", Assert(FALSE, "no"))
E14 == AssertError("The argument of atoi", 1 + "a")
E15 == AssertError("TLCGet(99) was undefined.", TLCGet(99))
E16 == Silent(Fails)
E17 == [i \in {2, 1, 3} |-> Silent(i \div (i - 2))]
E18 == <<1, Silent(1 \div 0), {k \in 1..3 : ~Silent(1 \div (k - 1))}, 2>>
E19 == AssertError("The second argument of \\div is 0.", AssertError("x", 1 \div 0))
E20 == AssertError("x", AssertError(1, 1))
E21 == \E i \in {1, 2} : Silent(IF i = 2 THEN 1 \div 0 ELSE i)
E22 == AssertError("The second argument of \\div is 0.", {k \in 1..3 : 1 \div (k - 1) = 1} = {})
E23 == AssertError("The second argument of \\div is 0.", Cardinality({k \in 1..3 : 1 \div (k - 1) = 1}))
E24 == AssertError("The second argument of \\div is 0.", SelectSeq(<<1, 2>>, LAMBDA k : 1 \div (k - 1) = 1))
E25 == AssertError("Attempted to check equality of integer 1 with non-integer:\n\"a\"", SelectSeq(<<1>>, LAMBDA k : k = "a"))
E26 == AssertError("The second argument of \\div is 0.", PrintT("first") /\ Fails = 1)
E27 == [Silent(Fails) EXCEPT ![1] = 2]
E28 == AssertError("Attempted to apply the operator TLCEval", TLCEval(1 \div 0))
E29 == AssertError("The second argument of \\div is 0.", TLCEval(1 \div 0))
E30 == AssertError("CHOOSE", CHOOSE i \in {} : TRUE)
E31 == AssertError("x", Cardinality(1 :> 1 (+) 2))
E32 == <<Silent(x \div 0), Silent(x), x>>
E33 == Silent(1 + Silent(1 \div 0))
E34 == AssertError("In evaluation, the identifier x is either undefined or not an operator.\nline 57, col 156 to line 57, col 156 of module ExtOperators", x')

\* TLCCache
E40 == <<TLCCache(1 + 1, 1), TLCCache(<<3>>, 1)>>
E41 == [i \in 1..3 |-> TLCCache(i, 1)]
E42 == [i \in 1..3 |-> TLCCache(i * i, i)]
E43 == [i \in 1..4 |-> TLCCache(i * i, i % 2)]
E44 == TLCCache([b |-> 2, a |-> 1], 1)
E45 == TLCCache({3, 1, 2}, {})
E46 == TLCCache(SUBSET {1, 2}, 1)
E47 == TLCCache(1 \div 0, 1)
E48 == TLCCache(1, 1 \div 0)
E50 == TLCCache(Nat, 1)
E51 == <<TLCCache(x + 1, x), TLCCache(x + 2, x)>>
E52 == [i \in 1..3 |-> TLCCache(x + i, 1)]
E53 == <<TLCSet(7, 0), [i \in 1..3 |-> TLCCache(Counted(i), 1)], TLCGet(7)>>
E54 == <<TLCSet(7, 0), [i \in 1..3 |-> TLCCache(Counted(i), i)], TLCGet(7)>>
E55 == <<TLCSet(7, 0), TLCCache(Counted(x), x), TLCGet(7)>>
E56 == <<TLCCache(PrintT("once"), 1), TLCCache(x = 5 /\ PrintT("state"), 1)>>
E57 == [i \in 1..4 |-> TLCCache(i, IF i < 3 THEN 1..2 ELSE {2, 1})]
E58 == [i \in 1..2 |-> TLCCache(i, IF i = 1 THEN [a |-> 1] ELSE "a" :> 1)]
E59 == LET F(a) == TLCCache(a + 1, a) IN <<F(1), F(x), F(1), F(2)>>
E60 == [i \in 1..2 |-> TLCCache(i, IF i = 1 THEN 1 ELSE "1")]
E61 == [i \in 1..2 |-> TLCCache(i, <<m, T_a>>)]

\* TLCEvalDefinition
E70 == TLCEvalDefinition("Plain")
E71 == TLCEvalDefinition("OfState")
E72 == TLCEvalDefinition("Nope")
E73 == TLCEvalDefinition("x")
E74 == TLCEvalDefinition(1)
E75 == TLCEvalDefinition("One")
E76 == TLCEvalDefinition("Two")
E77 == TLCEvalDefinition("Replaced")
E78 == TLCEvalDefinition("Prints")
E79 == TLCEvalDefinition("Fails")
E80 == TLCEvalDefinition("OfStep")
E81 == [n \in {"Plain", "OfState"} |-> TLCEvalDefinition(n)]
E82 == TLCEvalDefinition("Pla" \o "in")
E83 == TLCEvalDefinition("Len")
E84 == TLCEvalDefinition("Append")
E85 == TLCEvalDefinition("@@")
E86 == TLCEvalDefinition("m")
E87 == TLCEvalDefinition(1 \div 0)

\* TLCGetOrDefault, TLCGetAndSet
E90 == TLCGetOrDefault(50, "none")
E91 == <<TLCSet(51, {2, 1}), TLCGetOrDefault(51, "none")>>
E92 == TLCGetOrDefault("s:none", {3, 1})
E93 == <<TLCSet("s:some", 1), TLCGetOrDefault("s:some", 2)>>
E94 == TLCGetOrDefault("level", 7)
E95 == TLCGetOrDefault(-1, 7)
E96 == TLCGetOrDefault(<<1>>, 7)
E97 == TLCGetOrDefault(1 \div 0, 7)
E98 == TLCGetOrDefault(1, 1 \div 0)
E99 == <<TLCGetAndSet(52, +, 3, 10), TLCGet(52), TLCGetAndSet(52, +, 3, 10), TLCGet(52)>>
E100 == <<TLCGetAndSet("s:two", LAMBDA a, b : Append(a, b), 3, <<>>), TLCGet("s:two")>>
E101 == TLCGetAndSet("two", +, 1, 1)
E102 == TLCGetAndSet(1 \div 0, +, 1, 1)
E103 == TLCGetAndSet(53, LAMBDA a, b : a \div 0, 1, 1)

\* TLCModelValue
E110 == TLCModelValue("new")
E111 == TLCModelValue("m") = m
E112 == TLCModelValue("T_b") = T_a
E113 == TLCModelValue("S_b") = T_a
E114 == TLCModelValue("new") = TLCModelValue("ne" \o "w")
E115 == TLCModelValue(1)
E116 == {TLCModelValue("T_MV" \o ToString(i)) : i \in 1..3}
E117 == TLCModelValue("new") = 1
E118 == TLCModelValue("T_b") = 1
E119 == TLCModelValue("")
E120 == Cardinality({TLCModelValue("u"), TLCModelValue("u"), TLCModelValue("v")})
E121 == [a |-> TLCModelValue("has space"), b |-> ToString(TLCModelValue("x"))]
E122 == TLCModelValue(1 \div 0)
E123 == TLCModelValue("new") \in {m, 1}

\* AssertEq, TLCNoOp, TLCDefer
E130 == AssertEq(1, 1)
E131 == AssertEq(1, 2)
E132 == AssertEq({2, 1}, 1..2)
E133 == AssertEq([b |-> 1, a |-> 2], {3, 1})
E134 == AssertEq(1, "a")
E135 == TLCNoOp([b |-> 1, a |-> 2])
E136 == TLCNoOp(1 \div 0)
E137 == TLCDefer(PrintT("never"))

\* PickSuccessor
E140 == PickSuccessor(TRUE)
E141 == PickSuccessor(FALSE)
E142 == PickSuccessor(1)
E143 == PickSuccessor(1 \div 0)
E144 == PickSuccessor(PrintT("guard"))
=============================================================================
