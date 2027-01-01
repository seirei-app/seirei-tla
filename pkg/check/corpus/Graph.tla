---- MODULE Graph ----
EXTENDS Integers, Sequences, TLC, TLCExt
VARIABLES x, y

Init == x \in {0, 10} /\ y = {2, 1}
Up(n) == x' = x + n /\ y' = {x, x - 1}
Down == x = 2 /\ x' = 0 /\ UNCHANGED y
Next == x % 10 < 3 /\ ((\E n \in {1} : Up(n)) \/ Down)
Lost == x' = x + 1 /\ x < 2

Small == x < 2
Started == x # 10
AllStarted == x > 20
Grows == [][x' > x]_x
GrowsFirst == [][x' # 11]_x
Few == x < 2
Fails == x < 2 \/ 1 \div 0 = 1

Graph == PrintT(CounterExample)
Trace == PrintT(ToTrace(CounterExample))
Both == /\ PrintT(CounterExample)
        /\ PrintT(ToTrace(CounterExample))
        /\ PrintT(DOMAIN CounterExample)
        /\ PrintT(CounterExample.state = {} /\ CounterExample.action = {})
Inside == LET graph == CounterExample
              Of(g) == ToTrace(g)
          IN /\ PrintT(Len(Of(graph)))
             /\ PrintT(SelectSeq(<<1, 2, 3>>, LAMBDA i : i <= Len(ToTrace(CounterExample))))
             /\ PrintT({e[2].name : e \in graph.action})
             /\ PrintT([i \in 1..2 |-> Len(ToTrace(CounterExample)) + i])
             /\ graph = CounterExample
Written == PrintT(ToString(CounterExample)) /\ PrintT(ToString(ToTrace(CounterExample)))
NotAGraph == PrintT(ToTrace([action |-> {}, state |-> {}]))
OfNumber == PrintT(ToTrace(1))
Evaluated == PrintT(ToTrace(TLCEval(CounterExample)))
Asked == PrintT(<<CounterExample, ToTrace(CounterExample)>>)

Shown == [n |-> x, step |-> x' - x]
ShownMore == [x |-> x, z |-> ToString(y), _format |-> "%s is %s%n"]
ShownAsFunction == [name \in {"b", "a"} |-> IF name = "a" THEN x ELSE -x]
NoRecord == <<x, y>>
Broken == [n |-> x \div (x - 1)]
====
