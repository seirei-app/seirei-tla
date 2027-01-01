---- MODULE EffectSplit ----
(* TLC evaluates the constant arguments of actions and the bounds around them once, when it splits `Next`. There are *)
(* no registers yet, so an argument that reads one makes its definition a single action.                    *)
EXTENDS Integers, TLC
VARIABLES x
Bump == TLCSet(0, TLCGet(0) + 1)
Count == IF Bump THEN TLCGet(0) ELSE 0
T == INSTANCE TLC
Init == TLCSet(0, 0) /\ TLCSet(1, 7) /\ x = 0
Set(a) == x = 0 /\ x' = a
Both(a, b) == x = 0 /\ x' = <<a, b>>
Apply(F(_), a) == x = 0 /\ F(a) /\ x' = a
Apart(F(_)) == x = 0 /\ x' = 7 /\ F(1)
Ignored(a) == x = 0 /\ x' = 4
Direct == Set(TLCGet(0))
Next == \/ Set(Count)
        \/ Set(Count)
        \/ \E i \in {Count, Count + 10} : Set(i)
        \/ \E i \in {n \in SUBSET {1} : PrintT(n)} : Set(i)
        \/ Direct
        \/ Both(Print("one", 1), x)
        \/ Both(Print("first", 1), Print("second", 2))
        \/ Both(x, Print("never", 2))
        \/ Both(Print("before", 1), 1 \div 0)
        \/ Ignored(PrintT(x))
        \/ Set(Print(x, 1))
        \/ Apply(LAMBDA a : PrintT(a), 5)
        \/ Apart(LAMBDA a : PrintT(a))
        \/ LET n == Count IN Set(n)
        \/ LET n == Count IN Set(n + n)
        \/ PrintT("alone")
        \/ T!PrintT("other")
        \/ x < 0
        \/ T!TLCSet(0, 5)
        \/ TLCEval(TRUE)
        \/ TLCGet(1)
        \/ Nat
        \/ SortSeq(<<1>>, <)
====
