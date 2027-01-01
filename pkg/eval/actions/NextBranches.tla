----------------------------- MODULE NextBranches -----------------------------
(* The order of next states behind disjunctions, quantifiers and conditions.  *)
EXTENDS Integers

VARIABLES x, y

Init == x \in 0..1 /\ y = 0

To(a, b) == x' = a /\ y' = b

Or == y = 0 /\ (To(1, 1) \/ To(0, 2) \/ To(1, 1))
OrList == /\ y = 0
          /\ \/ x' = 0
             \/ x' = 1
          /\ \/ y' = 2
             \/ y' = 1
OrThenTest == (x' = 0 \/ x' = 1) /\ x' # x /\ y' = 0
OrWithFalse == x' = x /\ (FALSE \/ y' = 1 \/ y = 5 \/ y' = 2)
Exists == x = 0 /\ \E i \in {1, 0} : To(i, 1)
ExistsTwo == x = 0 /\ \E i \in {1, 0}, j \in 1..2 : To(i, j)
ExistsShared == x = 0 /\ \E i, j \in 0..1 : i <= j /\ To(i, j)
ExistsPattern == x = 0 /\ \E <<i, j>> \in {<<1, 2>>, <<0, 1>>}, k \in {0} : To(i + k, j)
ExistsEmpty == x = 0 /\ \E i \in {} : To(i, i)
ExistsEmptySecond == x = 0 /\ \E i \in 0..1, j \in {} : To(i, j)
ExistsNested == x = 0 /\ \E i \in 0..1 : \E j \in i..1 : To(j, i)
ExistsState == \E i \in {x, y, 1} : To(i, x)
ExistsPrimed == x' = 1 /\ \E i \in {x', y} : y' = i
Forall == \A i \in {1, 2, 3} : IF i = 1 THEN x' \in 0..1 ELSE IF i = 3 THEN y' \in {x' + 1, x'} ELSE x' + y' < 3
ForallEmpty == (\A i \in {} : FALSE) /\ To(1, 0)
ForallOne == \A i \in {1} : To(i, 2)
ForallTwo == \A i \in 1..2, j \in 1..2 : IF i + j = 2 THEN x' = 1 ELSE y' \in 0..(i + j)
If == IF x = 0 THEN To(1, y) ELSE To(0, y)
IfNested == IF x = 0 THEN IF y = 0 THEN To(1, 1) ELSE FALSE ELSE TRUE /\ To(0, 0)
IfPrimed == x' \in 0..1 /\ IF x' = 0 THEN y' = 0 ELSE y' \in 1..2
CaseFirst == CASE x = 0 -> To(1, 0) [] y = 0 -> To(0, 1) [] OTHER -> To(0, 0)
CaseOther == CASE x = 7 -> To(1, 0) [] OTHER -> To(0, 2)
CasePrimed == x' = 1 /\ CASE x' = 1 -> y' = 0 [] x = 0 -> y' = 1
Implies == x < 2 /\ (x = 0 => x' = 1) /\ (x = 1 => x' = 0) /\ y' = 0
ImpliesLast == x' = 0 /\ y' = 0 /\ (x = 1 => y = 1)
Guards == x = 0 /\ ~(x = 1) /\ x < 1 /\ TRUE /\ To(1, 0) /\ (x' > x <=> TRUE) /\ x' \in {1}
False == FALSE /\ To(1, 0)
NotEnabled == To(1, 0) /\ x = 7

Next == \/ Or \/ OrList \/ OrThenTest \/ OrWithFalse
        \/ Exists \/ ExistsTwo \/ ExistsShared \/ ExistsPattern \/ ExistsEmpty \/ ExistsEmptySecond
        \/ ExistsNested \/ ExistsState \/ ExistsPrimed
        \/ Forall \/ ForallEmpty \/ ForallOne \/ ForallTwo
        \/ If \/ IfNested \/ IfPrimed \/ CaseFirst \/ CaseOther \/ CasePrimed \/ Implies \/ ImpliesLast
        \/ Guards \/ False \/ NotEnabled
===============================================================================
