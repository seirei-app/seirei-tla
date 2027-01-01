---- MODULE Values ----
\* Values whose written form shows after they went through the queue of states.
EXTENDS Integers, Sequences, FiniteSets, TLC
CONSTANTS a, b, Value(_), M
VARIABLES step, v

Explicit(n) == {1, 2}
Interval(n) == 1..2
IntervalOfOne(n) == 3..3
EmptyInterval(n) == 2..1
Empty(n) == {}
Unordered(n) == {3, 1, 2, 1}
Union(n) == {2} \cup {1}
Filtered(n) == {i \in 1..5 : i % 2 = n % 2}
Mapped(n) == {n - i : i \in 1..3}
Fields(n) == [z |-> n, a |-> {1, 2}, m |-> 1..2]
OfTuple(n) == <<n, "a", {1, 2}, 1..2>>
Function(n) == [i \in {1, 2} |-> i + n]
FunctionOnInterval(n) == [i \in 1..2 |-> i + n]
FunctionOnStrings(n) == [i \in {"b", "a"} |-> n]
FunctionOnPairs(n) == [i \in {1, 2} \X {"p"} |-> i]
FunctionElsewhere(n) == [i \in 4..5 |-> i]
EmptyFunction(n) == [i \in {} |-> i]
Merged(n) == 1 :> "one" @@ 2 :> "two"
MergedFields(n) == "a" :> 1 @@ "b" :> n
Changed(n) == [[i \in 1..3 |-> 0] EXCEPT ![2] = n]
ChangedFields(n) == [[z |-> 0, a |-> 0] EXCEPT !.a = n]
Powerset(n) == SUBSET {1, 2}
Functions(n) == [{1, 2} -> {"a", "b"}]
Records(n) == [p : {1, 2}, q : {TRUE}]
Product(n) == {1, 2} \X {3}
Sequence(n) == Append(<<1>>, n)
Slice(n) == SubSeq(<<1, 2, 3>>, 2, 3)
EmptyTuple(n) == <<>>
MadeText(n) == "made" \o ToString(n)
MadeTexts(n) == {"z" \o "1", "a" \o "2", "made"}
ModelValues(n) == {b, a}
ModelValue(n) == a
ModelSet(n) == M
Mixed(n) == <<a, {a, b}, [k |-> b]>>
Nested(n) == {{2, 1}, 1..2, {}, {3}}
Booleans(n) == BOOLEAN
Evaluated(n) == TLCEval({i \in 1..3 : i > 1})
Choice(n) == CHOOSE s \in SUBSET {1, 2} : Cardinality(s) = 2
Difference(n) == (1..3) \ {2}
Range(n) == DOMAIN <<7, 8>>
Negative(n) == {0 - n, 0 - 3}

Init == step = 0 /\ v = Value(0)
Next == step < 2 /\ step' = step + 1 /\ v' = Value(step) /\ PrintT(<<"next", v, v'>>)
Keep == step < 2 /\ step' = step + 1 /\ UNCHANGED v /\ PrintT(<<"keep", v>>)
Shown == PrintT(v) /\ PrintT(<<"text", ToString(v)>>)
Same == PrintT(<<"same", v = Value(0)>>)
Wrong == step < 2
Message == Assert(step < 2, v)
Compared == step < 2 \/ v = v.nothing
Alias == [step |-> step, v |-> v, text |-> ToString(v)]
====
