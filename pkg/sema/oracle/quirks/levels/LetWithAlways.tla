---- MODULE LetWithAlways ----
CONSTANT C
Always == LET P == []C IN C
Leads == LET P == C ~> TRUE IN C
Both == LET P == C /\ []TRUE IN C
Ranges == LET P == \A y \in C : []TRUE IN C
====
