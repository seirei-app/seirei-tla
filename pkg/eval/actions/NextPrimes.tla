----------------------------- MODULE NextPrimes ------------------------------
(* A prime on a whole expression reads every variable in it from the next   *)
(* state.                                                                   *)
EXTENDS Integers

VARIABLES x, f

Init == x = 1 /\ f = [i \in 1..2 |-> i]

Sum == x + f[1]
Shifted(v, n) == v + n
Small == x < 3
Set(a, b) == x' = a /\ f' = [i \in 1..2 |-> b]
Any == x' \in 1..2 /\ f' \in {f, [f EXCEPT ![x] = 1], [f EXCEPT ![2] = 1]}

Expression == Any /\ (x + f[1])' = 3
Defined == Any /\ Sum' = 2
Operator == Any /\ Shifted(x, 1)' = 3
OperatorInside == Any /\ Shifted(x', x) = 2
Conjunction == Any /\ (x = 2 /\ f[1] = 1)'
DefinedPredicate == Any /\ Small' /\ (~Small)' = FALSE
Applied == Any /\ f'[x] = 2
AppliedBoth == Any /\ (f[x])' = 1
AppliedNext == Any /\ f[x'] = 2
Tuple == Any /\ <<x, f[2]>>' = <<1, 2>>
SetOf == Any /\ {x, f[1]}' = {1}
Quantified == Any /\ (\E i \in {x} : f[i] = 1)'
Chosen == Any /\ (CHOOSE i \in 1..2 : f[i] = f[1])' = x
Let == Any /\ (LET v == x + 1 IN v)' = 3
LetOutside == Any /\ LET v == x + 1 IN v' = v
Condition == Any /\ (IF x = 1 THEN f[1] ELSE f[2])' = 2
Function == x' = 2 /\ f' = [i \in 1..2 |-> ((x' + x + i) % 2) + 1]
Except == x' = f[x] /\ f' = [f EXCEPT ![x'] = 1 + ((@ + x') % 2)]
Given == (x)' = 2 /\ (f)' = f
Twice == Set(2, 1) /\ f'[1] + f[1] = 2
Mixed == Set(1, x) /\ x' + f'[x'] = x + f[x]

Next == \/ Expression \/ Defined \/ Operator \/ OperatorInside \/ Conjunction \/ DefinedPredicate
        \/ Applied \/ AppliedBoth \/ AppliedNext \/ Tuple \/ SetOf \/ Quantified \/ Chosen \/ Let \/ LetOutside
        \/ Condition \/ Function \/ Except \/ Given \/ Twice \/ Mixed
==============================================================================
