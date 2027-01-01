---- MODULE EffectCounters ----
(* A register shows how often TLC evaluates an expression. `Count` adds one to it and gives the number. `Left` comes *)
(* after an action that changes the register when the state is complete.                                            *)
EXTENDS Integers, TLC
VARIABLES x, y, z
Reset == TLCSet(0, 0)
Bump == TLCSet(0, TLCGet(0) + 1)
Count == IF Bump THEN TLCGet(0) ELSE 0
Now == TLCGet(0)
Id(a) == a
Thrice(a) == x' = a /\ y' = a /\ z' = a
Init == Reset /\ x = Count /\ y = Count /\ z = Now
Left == x' = Now /\ y' = -1 /\ z' = -1
Direct == Reset /\ x' = Count /\ y' = Count /\ z' = Now
InLet == Reset /\ LET n == Count IN x' = n /\ y' = n /\ z' = n
InLetValue == Reset /\ x' = (LET n == Count IN n + n) /\ y' = 0 /\ z' = Now
InLetTwice == Reset /\ LET n == Count m == n + n IN x' = m /\ y' = m /\ z' = Now
Argument == Reset /\ Thrice(Count)
Passed == Reset /\ LET n == Count IN Thrice(n)
PassedOn == Reset /\ LET n == Count m == n IN Thrice(Id(m))
Before == Reset /\ Bump /\ x' = Now /\ Bump /\ y' = Now /\ z' = 0
After == Reset /\ x' = 0 /\ y' = 0 /\ z' = 0 /\ Bump /\ Now > 0
AfterTwo == Reset /\ x' = 0 /\ y' = 0 /\ z' = 0 /\ (Bump \/ Bump) /\ (~Bump \/ Bump)
Branches == Reset /\ (x' = 1 \/ x' = 2 \/ x' = 1) /\ Bump /\ y' = Now /\ z' = 0
Members == Reset /\ x' \in {3, 1, 2} /\ y' = Count /\ z' \in {1, 2}
Shared == Reset /\ LET n == Count IN (x' = 1 \/ x' = 2) /\ y' = n /\ z' = n
SharedArgument(a) == (x' = 1 \/ x' = 2 \/ x' = 1) /\ y' = a /\ z' = a
Backtracks == Reset /\ SharedArgument(Count)
EarlyArgument(a) == a > 0 /\ SharedArgument(a)
Early == Reset /\ EarlyArgument(Count)
Primed(a) == x' = 1 /\ y' = a' /\ z' = a'
InPrime == Reset /\ Primed(Count)
InPrimedLet == Reset /\ x' = 1 /\ y' = (LET n == Count IN n + n)' /\ z' = Now
Guard == Reset /\ IF Bump THEN x' = Now /\ y' = 0 /\ z' = 0 ELSE FALSE
Cased == Reset /\ CASE ~Bump -> FALSE [] Bump -> x' = Now /\ y' = 0 /\ z' = 0
Implied == Reset /\ (Bump => x' = Now) /\ y' = 0 /\ z' = 0
Every == Reset /\ (\A i \in 1..3 : Bump) /\ x' = Now /\ y' = 0 /\ z' = 0
Some == Reset /\ (\E i \in 1..3 : Bump) /\ x' = Now /\ y' = 0 /\ z' = 0
Next == Direct \/ InLet \/ InLetValue \/ InLetTwice \/ Argument \/ Passed \/ PassedOn \/ Before \/ After \/ Left
        \/ AfterTwo \/ Left \/ Branches \/ Members \/ Shared \/ Backtracks \/ Early \/ InPrime \/ InPrimedLet
        \/ Guard \/ Cased \/ Implied \/ Every \/ Some \/ Left
====
