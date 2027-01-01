--------------------------- MODULE Formulas ---------------------------
(* Temporal formulas in a place where only a state predicate has a      *)
(* value.                                                               *)
EXTENDS Integers

VARIABLE x
Value_x == 0
Init == x = Value_x
Next == UNCHANGED x

EAlways == [](x = 0)
EEventually == <>(x = 0)
ELeadsTo == (x = 0) ~> (x = 1)
EPlusArrow == (x = 0) -+-> (x = 1)
EWeakFairness == WF_x(Next)
EStrongFairness == SF_x(Next)
ETemporalExists == \EE y : [](y = x)
ETemporalForAll == \AA y : [](y = x)
ENotReached == x = 1 /\ [](x = 0)
EReached == x = 0 /\ [](x = 0)
ENested == ~[]<>(x = 0)
EInList == /\ x = 0
           /\ <>(x = 1)
EInIf == IF x = 0 THEN [](x = 0) ELSE TRUE
EInExists == \E i \in {1} : <>(x = i)
=======================================================================
