---- MODULE EffectArguments ----
(* How often TLC evaluates arguments that it has to evaluate in several states or modes, and the parts of other *)
(* expressions. `Count` adds one to a register and gives the number.                                           *)
EXTENDS Integers, TLC, FiniteSets
VARIABLES x, y, step
Reset == step = 0 /\ step' = 1 /\ TLCSet(0, 0)
Bump == TLCSet(0, TLCGet(0) + 1)
Count == IF Bump THEN TLCGet(0) ELSE 0
Now == TLCGet(0)
Init == TLCSet(0, 0) /\ x = 0 /\ y = 0 /\ step = 0
Two(n) == x' = n \/ x' = n
Late(p, c) == (x' = 1 \/ x' = 2 \/ x' = 1) /\ (x' = 2 \/ c > 0) /\ c > 0 /\ p /\ y' = c
A1 == Reset /\ Late(Two(1), Count)
Mix(a) == a > 0 /\ (ENABLED (x' = a)) /\ x' = a /\ y' = <<a, Now>>
A2 == Reset /\ Mix(Count)
MixPassed(a) == Mix(a) /\ a < 100
A3 == Reset /\ MixPassed(Count)
Fun(f) == x' = f[1] /\ y' = <<f[1], f[2], Now>>
A4 == Reset /\ Fun([i \in {1, 2} |-> Count])
A5 == Reset /\ LET f[i \in 0..2] == IF i = 0 THEN Count ELSE f[i - 1] + 1 IN x' = f[2] /\ y' = <<f[1], Now>>
Ap(F(_), a) == F(a)
Ap0(F(_), a) == F(a) = F(a)
A6 == Reset /\ x' = Ap(LAMBDA a : a + a, Count) /\ y' = Now
A7 == Reset /\ x' = 3 /\ y' = <<Ap(', Count), Now, Ap0(', Count), Now>>
A8 == Reset /\ LET F(a) == a + Count IN x' = F(Count) /\ y' = F(1)
A9 == Reset /\ \A i \in 1..3 : (i = 1 => x' = Count) /\ (i = 2 => y' = Count) /\ Bump
B1 == Reset /\ x' = 1 /\ (\E i \in {Count, Count} : y' = i) /\ Bump
B2 == Reset /\ x' = [[i \in {1} |-> Count] EXCEPT ![Count] = @ + Count] /\ y' = Now
B3 == Reset /\ x' = [a |-> Count, b |-> Count].b /\ y' = Cardinality({n \in {Count, Count, Count} : n > 1})
B4 == Reset /\ x' = (CHOOSE n \in {Count, Count} : n > 1) /\ y' = (\E n \in 1..5 : Count = 3)
B5 == Reset /\ x' \in {Count} /\ x' \in {1, Count} /\ x' # Count /\ y' = Now
B7 == Reset /\ x' \in SUBSET {Count} /\ y' = Now
Next == A1 \/ A2 \/ A3 \/ A4 \/ A5 \/ A6 \/ A7 \/ A8 \/ A9 \/ B1 \/ B2 \/ B3 \/ B4 \/ B5 \/ B7
====
