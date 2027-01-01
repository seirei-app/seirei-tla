---- MODULE EvaluatedOnce ----
(* TLCEval remembers the value of a constant expression for good, but only where TLC has no name bound. What it *)
(* prints shows when it evaluates the expression. Every definition here is for one case only.                  *)
EXTENDS Integers, Sequences, Bags, TLC
VARIABLE x
Value_x == 7
Init == x = Value_x
Next == UNCHANGED x
I == INSTANCE EvaluatedOnceTarget WITH v <- x
Id(a) == a

Bare == x = 7 /\ TLCEval(PrintT("bare"))
Quantified == x = 7 /\ TLCEval(PrintT("quantified"))
InOperator == x = 7 /\ TLCEval(PrintT("operator"))
InLet == x = 7 /\ LET a == 1 IN TLCEval(PrintT("let"))
InLetOperator == x = 7 /\ LET F(a) == a IN TLCEval(PrintT("let operator"))
InArgument == x = 7 /\ Id(TLCEval(PrintT("argument")))
Varying == TLCEval(x = 7 /\ PrintT("varying"))
Parameter(a) == TLCEval(PrintT("parameter"))
InFunction == [i \in 1..2 |-> x = 7 /\ TLCEval(PrintT("function"))]
Fails == x = 7 /\ TLCEval(PrintT("fails") /\ 1 \div 0 = 1)
Bare2 == x = 7 /\ TLCEval(PrintT("called"))
Calls == x = 7 /\ Bare2
Ignored == x = 7 /\ TLCEval(PrintT("constant")) /\ TLCEval(Id(x) = 7 /\ PrintT("state"))

EBare == Bare /\ Bare
EQuantified == \A i \in 1..2 : Quantified
EInOperator == Id(InOperator) /\ InOperator
EInOperatorBody == LET F(a) == InOperator /\ a IN F(TRUE) /\ F(TRUE)
EInLet == InLet /\ InLet
EInLetOperator == InLetOperator /\ InLetOperator
EInArgument == InArgument /\ InArgument
EVarying == Varying /\ Varying
EParameter == x = 7 /\ Parameter(1) /\ Parameter(1)
EInFunction == InFunction
EFailsOnce == Fails
EFailsAgain == x = 7 /\ Fails
ECalls == Calls /\ Calls
EInstance == I!Bare /\ I!Bare
ESelect == SelectSeq(<<1, 2>>, LAMBDA n : x = 7 /\ TLCEval(PrintT("select")))
EIgnored == Ignored /\ Ignored
EUncounted == TLCEval(Print(x, 1))
ECounted == TLCEval(Print(1, x))
EUnused == LET F(a, b) == b IN TLCEval(F(x, 2))
EUnusedLet == TLCEval(LET a == x IN PrintT("unused"))
EUsedLet == TLCEval(LET a == x b == a IN PrintT(b))
EUsedOperator == TLCEval(LET F(a) == a + x IN F(1))
EUnordered == TLCEval(LET a == x IN ("zz" :> 1) (+) ("aa" :> 2))
ERegister == TLCSet(3, 1) /\ <<TLCEval(TLCGet(3)), TLCSet(3, 2), TLCEval(TLCGet(3))>>[1] = 1
====
