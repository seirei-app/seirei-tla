---- MODULE Kinds ----
EXTENDS Integers, Sequences, TLC
CONSTANTS Models, t_1
VARIABLE v

Model == CHOOSE m \in Models : TRUE
Values == <<
    -3, 2147483647, TRUE, "text", "q\"b\\n", Model, t_1, {}, <<>>, {2, 1}, 3..5, {"b", "a"}, <<1, <<"x">>>>
    , [b |-> 1, a |-> {TRUE}], [i \in 1..2 |-> i], [i \in 0..1 |-> i], [m \in Models |-> "m"], ("k" :> 1 @@ "j" :> 2)
    , (2 :> "two" @@ 1 :> "one"), (<<1, 2>> :> "pair"), ({1, 2} :> "set"), [x \in {} |-> x], SUBSET {1, 2}
    , {n \in 1..5 : n > 3}, [{1, 2} -> {0}], [f : {1, 2}], {1} \X {2, 3}, UNION {{1}, {2}}, [x \in {3, 5} |-> x]
    , {[a |-> 1, b |-> 2], [a |-> 1, b |-> 1]}, {<<2>>, <<1, 1>>}, TRUE :> FALSE, -2..-1, (-1 :> 1 @@ -2 :> 2)
>>
Init == v = 0
Next == v < Len(Values) /\ v' = v + 1
One(i) == IF i = 0 THEN 0 ELSE Values[i]

VARIABLE w
InitBoth == v = 0 /\ w = 0
NextBoth == v < Len(Values) /\ v' = v + 1 /\ w' = Values[v + 1]
Unfinished == v < Len(Values)
====
