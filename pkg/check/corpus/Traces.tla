---- MODULE Traces ----
\* How a trace names the actions and shows the states, with and without ALIAS.
EXTENDS Integers, Sequences, TLC
VARIABLES x, y, log

Init == x = 0 /\ y = {} /\ log = <<>>
Inits == x \in {0, 4} /\ y = {} /\ log = <<>>
Done(t) == log' = Append(log, t)
Add(n) == x' = x + n /\ y' = y \cup {n} /\ Done("add")
Pair(n, s) == x' = x + n /\ y' = y /\ Done(s)
Named == x = 0 /\ x' = 1 /\ y' = y /\ Done("named")
Inner == (x = 1 /\ Add(1)) \/ (x = 2 /\ Add(1) /\ TRUE)
Local == LET n == x + 1 IN x = 3 /\ x' = n /\ y' = y /\ Done("local")
LocalAction == LET Up(n) == x' = x + n /\ y' = {n} /\ Done("up") IN (x = 4 /\ Up(1)) \/ (x = 5 /\ Up(2))

Next ==
  \/ Named
  \/ Inner
  \/ Local
  \/ LocalAction
  \/ \E n \in {3, 1} : x = 7 /\ Add(n)
  \/ x = 8 /\ \E n \in {1}, s \in {"a", "b"} : Pair(n, s)
  \/ x = 9 /\ x' = 10 /\ y' = y /\ log' = <<"unnamed">>
  \/ \E n \in {1, 2} : \E s \in {"c"} : (x = 10 /\ Pair(n, s)) \/ (x = 12 /\ Pair(n, "d"))
  \/ IF x = 14 THEN Add(1) ELSE FALSE /\ UNCHANGED <<x, y, log>>
  \/ x = 15 /\ UNCHANGED y /\ [n \in {1} |-> x' = 16 /\ log' = log][1]
Quantified == \E n \in 1..3, r \in {[a |-> 1], [a |-> 2]}, t \in {<<1, "b">>} : x < 9 /\ x' = x + n + r.a /\ UNCHANGED <<y, log>>
Anonymous == x < 9 /\ x' = x + 1 /\ UNCHANGED <<y, log>>
Spec == Init /\ [][Next]_<<x, y, log>>
SpecInline == Init /\ [][x < 9 /\ x' = x + 1 /\ UNCHANGED <<y, log>>]_x
SpecQuantified == Init /\ [][\E n \in {1, 2} : x < 9 /\ x' = x + n /\ UNCHANGED <<y, log>>]_x

Short == x < 3
End == x < 16
Small == x < 8
NoStep == [][x' < 3]_x
Cut == x < 2

Record == [sum |-> x + 1, log |-> log]
OneField == [x |-> x]
SameNames == [log |-> log, y |-> y, x |-> x]
Number == x + 1
Tuple == <<x, log>>
Text == "text"
Set == {x}
FunctionOfNumbers == [i \in {1, 2} |-> x + i]
FunctionOfStrings == [i \in {"p", "q"} |-> x]
Singleton == "p" :> x @@ "q" :> y
Primes == [x |-> x, next |-> x', grows |-> x' > x]
WithLevel == [x |-> x, level |-> TLCGet("level")]
NextLevel == [x |-> x, level |-> TLCGet("level"), next |-> TLCGet("level")']
Failing == [x |-> x, bad |-> IF x = 1 THEN Head(<<>>) ELSE 1]
FailingAssert == [x |-> x, bad |-> Assert(x # 1, "one")]
FailingPrime == [x |-> x, bad |-> IF x' = 2 THEN x' = "a" ELSE TRUE]
FailingRecursion == [x |-> x, bad |-> CHOOSE i \in {} : TRUE]
Prints == [x |-> PrintT(<<"alias", x>>)]
Enables == [x |-> x, enabled |-> ENABLED Next, named |-> ENABLED Named]
Lazy == [set |-> {i \in 1..3 : i > x}, function |-> [i \in 1..2 |-> x], range |-> 1..2, choice |-> SUBSET {1}]
====
