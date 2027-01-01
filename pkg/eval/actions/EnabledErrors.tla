---------------------------- MODULE EnabledErrors ----------------------------
(* Every error that ENABLED can raise, one in each action.                  *)
EXTENDS Integers

VARIABLES x, y

Five == 5
Has(p) == p
Keep(v) == UNCHANGED v
To(a, b) == x' = a /\ y' = b

Init == x = 0 /\ y = 0

Number == 5
Definition == Five
Bound == \E i \in {x} : i
Argument == Has(5)
SetValue == {1}
LastNumber == x' = 1 /\ 5
Applied == x[1]
AppliedValue == <<1, 2>>[1]
AppliedOutside == [i \in 0..1 |-> x' = i][2]
AppliedExcept == [[i \in 0..1 |-> x' = i] EXCEPT ![1] = FALSE][0]
If == IF x THEN x' = 1 ELSE x' = 2
CaseGuard == CASE x -> x' = 1 [] OTHER -> x' = 2
Case == CASE x = 7 -> x' = 1 [] x = 8 -> x' = 2
Implies == x => x' = 1
Member == x' \in 5
MemberInfinite == x' \in Nat
SubsetOf == x' \subseteq 5
ReadEarly == x' = y' /\ y' = 1
ReadEarlySum == x' + 1 = 2
ReadEarlyPrimed == x' = 1 /\ (x + y)' = 1 /\ y' = 0
ReadGreater == x' > x
UnchangedEarly == UNCHANGED (x + y)
UnchangedEarlyPredicate == UNCHANGED (x = 0) /\ x' = 0
UnchangedParameter == Keep(x)
UnchangedParameterPredicate == Keep(x = 0)
UnchangedOrder == UNCHANGED <<x, 1 \div x, 2 \div x>>
UnchangedFails == UNCHANGED (1 \div x)
AngleEarly == <<x' = 1>>_<<x, y>>
AngleNumber == <<5>>_x
BoxNumber == [5]_x
AfterTrue == x' = 1 \/ x' = 1 \div x
AfterFalse == (x' = 1 /\ x' = 2) \/ x' = 1 \div x
Cast == x' = 1 + "a"
Exists == \E i \in Nat : x' = i
Forall == \A i \in Nat : x' = i
ExistsUnbounded == \E i : x' = i
ForallUnbounded == \A i : x' = i
ChosenUnbounded == CHOOSE i : i
Compare == x' = 1 /\ x' = "a"
Inner == x' = 1 /\ ENABLED (y' = 1 \div x)

Next ==
  \/ x = 0 /\ y = 0 /\ To(1, 1) /\ ENABLED Number
  \/ x = 0 /\ y = 0 /\ To(1, 2) /\ ENABLED Definition
  \/ x = 0 /\ y = 0 /\ To(1, 3) /\ ENABLED Bound
  \/ x = 0 /\ y = 0 /\ To(1, 4) /\ ENABLED Argument
  \/ x = 0 /\ y = 0 /\ To(1, 5) /\ ENABLED SetValue
  \/ x = 0 /\ y = 0 /\ To(1, 6) /\ ENABLED LastNumber
  \/ x = 0 /\ y = 0 /\ To(1, 7) /\ ENABLED Applied
  \/ x = 0 /\ y = 0 /\ To(1, 8) /\ ENABLED AppliedValue
  \/ x = 0 /\ y = 0 /\ To(1, 9) /\ ENABLED AppliedOutside
  \/ x = 0 /\ y = 0 /\ To(1, 10) /\ ENABLED AppliedExcept
  \/ x = 0 /\ y = 0 /\ To(1, 11) /\ ENABLED If
  \/ x = 0 /\ y = 0 /\ To(1, 12) /\ ENABLED CaseGuard
  \/ x = 0 /\ y = 0 /\ To(1, 13) /\ ENABLED Case
  \/ x = 0 /\ y = 0 /\ To(1, 14) /\ ENABLED Implies
  \/ x = 0 /\ y = 0 /\ To(1, 15) /\ ENABLED Member
  \/ x = 0 /\ y = 0 /\ To(1, 16) /\ ENABLED MemberInfinite
  \/ x = 0 /\ y = 0 /\ To(1, 17) /\ ENABLED SubsetOf
  \/ x = 0 /\ y = 0 /\ To(1, 18) /\ ENABLED ReadEarly
  \/ x = 0 /\ y = 0 /\ To(1, 19) /\ ENABLED ReadEarlySum
  \/ x = 0 /\ y = 0 /\ To(1, 20) /\ ENABLED ReadEarlyPrimed
  \/ x = 0 /\ y = 0 /\ To(1, 21) /\ ENABLED ReadGreater
  \/ x = 0 /\ y = 0 /\ To(1, 22) /\ ENABLED UnchangedEarly
  \/ x = 0 /\ y = 0 /\ To(1, 23) /\ ENABLED UnchangedEarlyPredicate
  \/ x = 0 /\ y = 0 /\ To(1, 24) /\ ENABLED UnchangedParameter
  \/ x = 0 /\ y = 0 /\ To(1, 25) /\ ENABLED UnchangedParameterPredicate
  \/ x = 0 /\ y = 0 /\ To(1, 26) /\ ENABLED UnchangedOrder
  \/ x = 0 /\ y = 0 /\ To(1, 27) /\ ENABLED UnchangedFails
  \/ x = 0 /\ y = 0 /\ To(1, 28) /\ ENABLED AngleEarly
  \/ x = 0 /\ y = 0 /\ To(1, 29) /\ ENABLED AngleNumber
  \/ x = 0 /\ y = 0 /\ To(1, 30) /\ ENABLED BoxNumber
  \/ x = 0 /\ y = 0 /\ To(1, 31) /\ ENABLED AfterTrue
  \/ x = 0 /\ y = 0 /\ To(1, 32) /\ ENABLED AfterFalse
  \/ x = 0 /\ y = 0 /\ To(1, 33) /\ ENABLED Cast
  \/ x = 0 /\ y = 0 /\ To(1, 34) /\ ENABLED Exists
  \/ x = 0 /\ y = 0 /\ To(1, 35) /\ ENABLED Forall
  \/ x = 0 /\ y = 0 /\ To(1, 36) /\ ENABLED ExistsUnbounded
  \/ x = 0 /\ y = 0 /\ To(1, 37) /\ ENABLED ForallUnbounded
  \/ x = 0 /\ y = 0 /\ To(1, 38) /\ ENABLED ChosenUnbounded
  \/ x = 0 /\ y = 0 /\ To(1, 39) /\ ENABLED Compare
  \/ x = 0 /\ y = 0 /\ To(1, 40) /\ ENABLED Inner
==============================================================================
