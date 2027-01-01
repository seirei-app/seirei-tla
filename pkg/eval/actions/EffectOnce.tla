---- MODULE EffectOnce ----
(* `TLCEval` keeps the value of a constant expression for good where TLC has bound no name. For an action, a `LET` *)
(* binds none, but an argument and a quantifier do. In a value and in `ENABLED` a `LET` binds each name for what    *)
(* comes after it. A second `ENABLED` inside the first counts as a name, too.                                       *)
EXTENDS Integers, TLC, EffectOnceTarget
VARIABLES x, y, step
I == INSTANCE EffectOnceVariables WITH u <- x, v <- x
Reset == step = 0 /\ step' = 1 /\ TLCSet(0, 0)
Init == TLCSet(0, 0) /\ x = 0 /\ y = 0 /\ step = 0
Twice(p) == p /\ p /\ x' = Now /\ y' = 0
Plain == Reset /\ TLCEval(Bump) /\ x' = Now /\ y' = 0
Again == Plain
Inside == Reset /\ OnceBumped /\ OnceBumped /\ x' = Now /\ y' = 0
InLet == Reset /\ LET n == 1 IN TLCEval(Bump) /\ x' = Now /\ y' = n
OfLet == Reset /\ LET n == Count IN TLCEval(n) > 0 /\ x' = TLCEval(n) /\ y' = Now
LetOnce == Reset /\ LET b == TLCEval(Bump) IN b /\ b /\ x' = Now /\ y' = 0
Parameter(n) == Reset /\ TLCEval(Bump) /\ x' = Now /\ y' = n
Argument == Reset /\ Twice(TLCEval(Bump))
Bound == \E i \in 1..2 : Reset /\ TLCEval(Bump) /\ x' = Now /\ y' = i
InValue == Reset /\ x' = (LET n == 1 IN IF TLCEval(Bump) THEN Now ELSE n) /\ y' = 0
Varying == Reset /\ TLCEval(x = 0 /\ Bump) /\ x' = Now /\ y' = 0
Enables == Reset /\ (ENABLED (TLCEval(Bump) /\ x' = 1)) /\ x' = Now /\ y' = 0
EnablesLet == Reset /\ (ENABLED (LET n == 1 IN TLCEval(Bump) /\ x' = n)) /\ x' = Now /\ y' = 0
EnablesTwice == Reset /\ (ENABLED (ENABLED (TLCEval(Bump) /\ x' = 1))) /\ x' = Now /\ y' = 0
InInstance == Reset /\ I!Once /\ x' = Now /\ y' = 0
InstanceEnables == Reset /\ I!Enables /\ x' = Now /\ y' = 0
ListsSet == Reset /\ x' = TLCEval({i \in SUBSET {1, 2} : Bump}) /\ y' = Now
Primed == Reset /\ x' = 5 /\ y' = TLCEval(x')
LetBound == Reset /\ LET t == TLCEval(Bump) IN \E i \in 1..2 : t /\ x' = Now /\ y' = i
LetNested == Reset /\ LET t == TLCEval(Bump) s == t IN LET r == s q == r IN \E i \in 1..2 : LET p == q IN p /\ x' = Now /\ y' = i
LetFree == Reset /\ LET t == TLCEval(Bump) s == t IN LET r == s IN (\E i \in 1..2 : TRUE) /\ r /\ x' = Now /\ y' = 0
LetValue == Reset /\ LET t == TLCEval(Bump) IN \E i \in 1..2 : x' = (IF t THEN Now ELSE 0) /\ y' = i
LetUnchanged == Reset /\ LET v == <<x, IF TLCEval(Bump) THEN 1 ELSE 1>> IN \E i \in 1..2 : UNCHANGED v /\ y' = <<i, Now>>
FirstName == Reset /\ x' = (LET b == TLCEval(Bump) IN IF b /\ b THEN Now ELSE 0) /\ y' = Now
SecondName == Reset /\ x' = (LET n == 1 b == TLCEval(Bump) IN IF b THEN Now ELSE n) /\ y' = Now
EnablesFirst == Reset /\ (ENABLED (LET b == TLCEval(Bump) IN b /\ x' = 1)) /\ x' = Now /\ y' = 0
EnablesSecond == Reset /\ (ENABLED (LET n == 1 b == TLCEval(Bump) IN b /\ x' = n)) /\ x' = Now /\ y' = 0
All == Plain \/ Again \/ Inside \/ InLet \/ OfLet \/ LetOnce \/ Parameter(3) \/ Argument \/ Bound \/ InValue \/ Varying \/ Enables
       \/ EnablesLet \/ EnablesTwice \/ InInstance \/ InstanceEnables \/ ListsSet \/ Primed
       \/ LetBound \/ LetNested \/ LetFree \/ LetValue \/ LetUnchanged
       \/ FirstName \/ SecondName \/ EnablesFirst \/ EnablesSecond
Next == All \/ All
====
