----------------------------- MODULE NextErrors ------------------------------
(* Every error that a next-state relation can raise, one in each action.    *)
(* The states before an error count.                                        *)
EXTENDS Integers

VARIABLES x, y

Five == 5
To(a, b) == x' = a /\ y' = b
Has(p) == p /\ To(1, 1)
RECURSIVE Loop(_), Again(_)
Loop(n) == 1 + Loop(n + 1)
Again(n) == IF n = 0 THEN 7 ELSE To(n, 1) \/ Again(n - 1)

Init == x = 0 /\ y = 0

Number == x = 0 /\ y = 0 /\ (5 /\ To(1, 1))
Definition == x = 0 /\ y = 0 /\ (Five /\ To(1, 1))
Bound == x = 0 /\ y = 0 /\ (\E i \in {x} : i /\ To(1, 1))
Argument == x = 0 /\ y = 0 /\ (Has(5))
LastNumber == x = 0 /\ y = 0 /\ (To(1, 1) /\ 5)
LastDefinition == x = 0 /\ y = 0 /\ (To(1, 1) /\ Five)
SetValue == x = 0 /\ y = 0 /\ ({1} /\ To(1, 1))
Applied == x = 0 /\ y = 0 /\ (x[1] /\ To(1, 1))
AppliedValue == x = 0 /\ y = 0 /\ (<<1, 2>>[1] /\ To(1, 1))
AppliedOutside == x = 0 /\ y = 0 /\ ([i \in 0..1 |-> x' = i /\ y' = 0][2])
AppliedExcept == x = 0 /\ y = 0 /\ ([[i \in 0..1 |-> x' = i /\ y' = 0] EXCEPT ![1] = FALSE][0])
If == x = 0 /\ y = 0 /\ (IF x THEN To(1, 1) ELSE To(0, 0))
CaseGuard == x = 0 /\ y = 0 /\ (CASE x -> To(1, 1) [] OTHER -> To(0, 0))
Case == x = 0 /\ y = 0 /\ (CASE x = 7 -> To(1, 1) [] x = 8 -> To(0, 0))
Implies == x = 0 /\ y = 0 /\ (x => To(1, 1))
Member == x = 0 /\ y = 0 /\ (x' \in 5 /\ y' = 0)
MemberInfinite == x = 0 /\ y = 0 /\ (x' = 1 /\ y' \in Nat)
SubsetOf == x = 0 /\ y = 0 /\ (x' = 1 /\ y' \subseteq 5)
ReadEarly == x = 0 /\ y = 0 /\ (x' = y' /\ y' = 1)
ReadEarlySum == x = 0 /\ y = 0 /\ (x' + 1 = 2 /\ To(1, 1))
ReadEarlyPrimed == x = 0 /\ y = 0 /\ ((x + y)' = 2 /\ To(1, 1))
UnchangedEarly == x = 0 /\ y = 0 /\ (x' = 0 /\ UNCHANGED (x + y) /\ y' = 0)
UnchangedEarlyVariable == x = 0 /\ y = 0 /\ (UNCHANGED (x = 0) /\ To(1, 1))
UnchangedFails == x = 0 /\ y = 0 /\ (To(1, 1) /\ UNCHANGED (1 \div x))
UnchangedTuple == x = 0 /\ y = 0 /\ (UNCHANGED <<x, y, 1 \div x, 2 \div x>>)
AngleEarly == x = 0 /\ y = 0 /\ (<<x' = 1>>_<<x, y>> /\ y' = 1)
BoxNumber == x = 0 /\ y = 0 /\ ([5]_<<x, y>>)
AngleNumber == x = 0 /\ y = 0 /\ (<<5>>_<<x, y>>)
AfterStates == x = 0 /\ y = 0 /\ (\E i \in {1, 2, x} : To(6 \div i, 1))
AfterDisjunct == x = 0 /\ y = 0 /\ ((x = 0 /\ To(1, 1)) \/ To(1 \div x, 1) \/ To(0, 1))
Cast == x = 0 /\ y = 0 /\ (x' = 1 + "a" /\ y' = 0)
CastLess == x = 0 /\ y = 0 /\ (To(1, 1) /\ x' < {1})
Overflow == x = 0 /\ y = 0 /\ (x' = Loop(0) /\ y' = 0)
Chosen == x = 0 /\ y = 0 /\ (x' = (CHOOSE i \in 1..2 : i > 2) /\ y' = 0)
Exists == x = 0 /\ y = 0 /\ (\E i \in Nat : To(i, 1))
ExistsNumber == x = 0 /\ y = 0 /\ (\E i \in 5 : To(i, 1))
Forall == x = 0 /\ y = 0 /\ (\A i \in Nat : To(i, 1))
ForallLast == x = 0 /\ y = 0 /\ (\A i \in 1..3 : To(1, 1) /\ 6 \div (3 - i) > 1)
ExistsUnbounded == x = 0 /\ y = 0 /\ (\E i : To(i, 1))
ForallUnbounded == x = 0 /\ y = 0 /\ (\A i : To(i, 1))
ChosenUnbounded == x = 0 /\ y = 0 /\ ((CHOOSE i : i) /\ To(1, 1))
Compare == x = 0 /\ y = 0 /\ (x' = 1 /\ x' = "a" /\ y' = 0)
CompareMember == x = 0 /\ y = 0 /\ (x' = 1 /\ x' \in {"a", "b"} /\ y' = 0)
Sort == x = 0 /\ y = 0 /\ (To({<<1>>, <<"a">>}, 1))
Recursive == x = 0 /\ y = 0 /\ (Again(2))
Enabled == x = 0 /\ y = 0 /\ (ENABLED (x' = 1 \div x) /\ To(1, 1))
LastOr == x = 0 /\ y = 0 /\ (To(1, 1) /\ (x = 0 \/ 5))

Next ==
  \/ Number
  \/ Definition
  \/ Bound
  \/ Argument
  \/ LastNumber
  \/ LastDefinition
  \/ SetValue
  \/ Applied
  \/ AppliedValue
  \/ AppliedOutside
  \/ AppliedExcept
  \/ If
  \/ CaseGuard
  \/ Case
  \/ Implies
  \/ Member
  \/ MemberInfinite
  \/ SubsetOf
  \/ ReadEarly
  \/ ReadEarlySum
  \/ ReadEarlyPrimed
  \/ UnchangedEarly
  \/ UnchangedEarlyVariable
  \/ UnchangedFails
  \/ UnchangedTuple
  \/ AngleEarly
  \/ BoxNumber
  \/ AngleNumber
  \/ AfterStates
  \/ AfterDisjunct
  \/ Cast
  \/ CastLess
  \/ Overflow
  \/ Chosen
  \/ Exists
  \/ ExistsNumber
  \/ Forall
  \/ ForallLast
  \/ ExistsUnbounded
  \/ ForallUnbounded
  \/ ChosenUnbounded
  \/ Compare
  \/ CompareMember
  \/ Sort
  \/ Recursive
  \/ Enabled
  \/ LastOr
==============================================================================
