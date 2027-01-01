---- MODULE EffectEnabled ----
(* `ENABLED` evaluates as often as TLC does, and stops at the first state. *)
EXTENDS Integers, TLC
VARIABLES x, y
Reset == TLCSet(0, 0)
Bump == TLCSet(0, TLCGet(0) + 1)
Count == IF Bump THEN TLCGet(0) ELSE 0
Now == TLCGet(0)
Init == Reset /\ x = 1 /\ y = 1
Show(e) == x' = e /\ y' = Now
First == Reset /\ Show(ENABLED (Bump /\ x' = 1))
Two == Reset /\ Show(ENABLED (Bump /\ x' \in 1..3 /\ Bump /\ x' = 2 /\ Bump))
Complete == Reset /\ Show(ENABLED (x' = 1 /\ y' = 1 /\ (~Bump \/ Bump \/ Bump)))
Stuck == Reset /\ Show(ENABLED (x' = 1 /\ Bump /\ x' = 2 /\ Bump))
InLet == Reset /\ Show(ENABLED (LET n == Count IN x' = n /\ y' = n /\ n = 1))
InLetFormula == Reset /\ Show(ENABLED (LET b == Bump IN b /\ b /\ x' = 1))
Uses(n) == x' = n /\ y' = n /\ n = 1
InArgument == Reset /\ Show(ENABLED Uses(Count))
Around(n) == x' = n /\ y' = <<ENABLED (x' = n /\ y' = n), n, Now>>
Crosses == Reset /\ Around(Count)
Unchanged(n) == x' = (ENABLED UNCHANGED (n + n)) /\ y' = Now
Keeps == Reset /\ Unchanged(Count)
KeepsLet == Reset /\ x' = (ENABLED (LET n == Count IN UNCHANGED (n + n + n))) /\ y' = Now
KeepsSame == Reset /\ x' = (ENABLED (LET n == Now IN UNCHANGED (n + n))) /\ y' = Now
Angled(n) == x' = (ENABLED <<x' = 2>>_(n + n + x)) /\ y' = Now
Angles == Reset /\ Angled(Count)
Boxes == Reset /\ Show(ENABLED [Bump /\ FALSE]_(IF Bump THEN x ELSE y))
Primes == Reset /\ Show(ENABLED (x' = 1 /\ (LET n == Count IN n + n)' = 3))
Tuple == Reset /\ Show(ENABLED UNCHANGED <<Count, Count, Count>>)
Twice == Reset /\ Show(ENABLED (ENABLED (Bump /\ x' = 1) /\ Bump))
Next == First \/ Two \/ Complete \/ Stuck \/ InLet \/ InLetFormula \/ InArgument \/ Crosses \/ Keeps \/ KeepsLet \/ KeepsSame
        \/ Angles \/ Boxes \/ Primes \/ Tuple \/ Twice
====
