---- MODULE Values ----
EXTENDS Integers, Sequences, TLC
CONSTANTS Models, t_1
VARIABLES v, w
List == <<
    -3, 2147483647, TRUE, "text", "q\"b\\n", {}, <<>>, {2, 1}, 3..5, {"b", "a"}, <<1, <<"x">>>>, Models, t_1
    , [b |-> 1, a |-> {TRUE}], [i \in 1..2 |-> i], [i \in 0..1 |-> i], [m \in Models |-> "m"], ("k" :> 1 @@ "j" :> 2)
    , (<<1, 2>> :> "pair"), [x \in {} |-> x], SUBSET {1, 2}, {n \in 1..5 : n > 3}, [f : {1, 2}], {1} \X {2, 3}, -2..-1
>>
Init == v = 0 /\ w = 0
Next == v < Len(List) /\ v' = v + 1 /\ w' = List[v + 1]
Unfinished == v < Len(List)
====
