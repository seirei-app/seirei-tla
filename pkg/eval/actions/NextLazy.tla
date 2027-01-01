------------------------------ MODULE NextLazy -------------------------------
(* An argument or a definition of a LET stands for its expression. It can   *)
(* be read in both states, and be a condition in one place and an action    *)
(* in another.                                                              *)
EXTENDS Integers

VARIABLES x, y

Even(v) == \/ v \in 0..5 /\ v % 2 = 0
           \/ v = 7

Init == Even(x) /\ x < 5 /\ y = 0

Flip(v) == v' = 4 - v /\ v' # v
Both(p) == p /\ p
Either(p, q) == (p /\ q) \/ (q /\ p)
Cached(p) == x' = (IF p THEN 2 ELSE 0) /\ p /\ UNCHANGED y
Ignore(p, q) == q
Reuse(e) == x' = e /\ y' = e + e
Pass(v, w) == Reuse(v + w)
Swap(v, w) == v' = w /\ w' = v

Argument == Flip(x) /\ UNCHANGED y
ArgumentPrimed == Even(x') /\ x' < 7 /\ UNCHANGED y
ArgumentPrimedLast == y' = 0 /\ Even(x') /\ x' < 7
ActionTwice == Both(x' = 2) /\ UNCHANGED y
ConditionTwice == Both(x = 2) /\ x' = 0 /\ UNCHANGED y
MixedTwice == Both(x = 2 /\ x' = 4) /\ UNCHANGED y
ConditionAndAction == Either(x = 0, x' = 2) /\ UNCHANGED y
CachedCondition == Cached(x = 0)
CachedConditionFalse == Cached(x = 9)
NotNeeded == Ignore(1 \div 0, x' = 0) /\ UNCHANGED y
InBothStates == LET v == x IN v' = v /\ UNCHANGED y
LetNext == LET v == x' + 1 IN x' \in {0, 2, 4} /\ y' = v - 1 /\ v < 4
LetOld == LET v == x + 1 IN x' \in {0, 2, 4} /\ v > x' /\ y' = v - 1 - x
LetAction == LET a == x' = 0 IN a /\ y' = 0 /\ a
LetActionOr == LET a == x' = 0 IN (a \/ x' = 2) /\ y' = (IF a THEN 2 ELSE 0)
LetNested == LET v == x
                 w == v
                 a == w' = 2 IN a /\ y' = w - v
LetShadowsState == \E i \in {0, 2} : LET v == x' + i IN x' \in {0, 2} /\ v = 2 /\ y' = v
ReadLater == x' \in {0, 2} /\ Reuse(x')
Chain == x < 2 /\ Pass(x, 2)
Swapped == Swap(x, y)
SwappedAgain == LET v == x IN Swap(v, y)
CachedInLoop == LET v == x + y IN \E i \in {0, 2, 4} : v >= i /\ x' = i /\ y' = 0
CachedBeforePrime == LET v == x + y IN v < 9 /\ x' \in {0, 2} /\ y' = 0 /\ v' < v

Next == \/ Argument \/ ArgumentPrimed \/ ArgumentPrimedLast \/ ActionTwice \/ ConditionTwice \/ MixedTwice
        \/ ConditionAndAction \/ CachedCondition \/ CachedConditionFalse \/ NotNeeded \/ InBothStates
        \/ LetNext \/ LetOld \/ LetAction \/ LetActionOr
        \/ LetNested \/ LetShadowsState \/ ReadLater \/ Chain \/ Swapped \/ SwappedAgain
        \/ CachedInLoop \/ CachedBeforePrime
==============================================================================
