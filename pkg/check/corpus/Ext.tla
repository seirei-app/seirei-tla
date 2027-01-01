---- MODULE Ext ----
EXTENDS Integers, Sequences, FiniteSets, TLC, TLCExt, Randomization
VARIABLES x, y

Init == x = 0 /\ y = {TLCModelValue("new"), TLCModelValue("b")}
Next == x < 3 /\ x' = x + 1 /\ y' = y \cup {TLCModelValue("m" \o ToString(x))}
Values == PrintT(<<x, y, TLCModelValue("new") \in y, TLCModelValue("b") \in y, Cardinality(y)>>)

Counted(v) == IF TLCSet(1, TLCGetOrDefault(1, 0) + 1) THEN v ELSE v
CacheState == /\ TLCSet(1, 0)
              /\ PrintT(<<"state", TLCCache(Counted(x * 2), x), TLCCache(Counted(x * 3), x), TLCGet(1)>>)
CacheConstant == /\ TLCSet(1, 0)
                 /\ PrintT(<<"constant", [i \in 1..3 |-> TLCCache(Counted(i * i), i % 2)], TLCGet(1)>>)
CacheStep == /\ TLCSet(1, 0)
             /\ PrintT(<<"step", TLCCache(Counted(x' * 2), x), TLCGet(1)>>)
CachedNext == x < 3 /\ x' = TLCCache(x + 1, x) /\ y' = y
CachedAction == x < 3 /\ TLCCache(x' = x + 1 /\ y' = y, x)

(* With -tool TLC puts marks into the messages that have a code, so AssertError never finds those. These have none. *)
Errors == PrintT(<<AssertError("Attempted to check equality of integer 0 with non-integer:\n\"a\"", x = "a"), AssertError("x", x = 1)>>)
StepErrors == PrintT(AssertError("Attempted to check equality of integer 2 with non-integer:\n\"a\"", x' = "a"))
ErrorInNext == AssertError("Attempted to check equality of integer 0 with non-integer:\n\"a\"", x = "a") /\ x' = 1 /\ y' = {}
ErrorInInit == x = 0 /\ y = {} /\ AssertError("Attempted to check equality of integer 0 with non-integer:\n\"a\"", x = "a")
Uncaught == AssertError("x", 1) \/ 1 \div x > 1

Named == PrintT(<<TLCEvalDefinition("Small"), TLCEvalDefinition("Double")>>)
Small == x < 2
Double == x * 2
NamedInvariant == TLCEvalDefinition("Small")
Prints == PrintT(TLCFP(<<x, y = {}>>))
Later == TLCDefer(PrintT("later")) /\ Next
Updated == PrintT(<<TLCGetAndSet("s:sum", +, x, 100), TLCGet("s:sum")>>)
Start == TLCSet("s:sum", 0) /\ Init

RandomInit == x \in RandomSetOfSubsets(6, 3, 1..8) /\ y = RandomSubset(2, 1..9)
RandomSteps == UNCHANGED <<x, y>>
Seen == PrintT(<<x, y>>)
Sizes == x >= 0 /\ PrintT(<<Cardinality(RandomSubset(3, 1..50)), RandomSetOfSubsets(3, 2, 1..2), RandomSubset(5, 1..5)>>)
ASSUME PrintT(<<RandomSubset(3, 1..50), RandomElement(1..50), RandomSetOfSubsets(3, 2, 1..6)>>)
====
