---- MODULE StandardActions ----
(* Operators of the standard modules in actions, also with operators that read the next state. *)
EXTENDS Integers, Sequences, FiniteSets, Bags, TLC
VARIABLES q, n
I == INSTANCE StandardActionsTarget WITH a <- n, b <- n, s <- q
Init == q = <<>> /\ n = 0
Push(e) == Len(q) < 2 /\ q' = Append(q, e) /\ n' = Len(q')
Pop == q # <<>> /\ q' = Tail(q) /\ n' = Head(q)
Choose2 == q' \in Seq({1, 2}) /\ n' = 0
Picks == q' \in {<<1, 2, 3>>, <<3, 1>>} /\ n' = Len(SelectSeq(q', LAMBDA e : e > n)) + Len(SelectSeq(<<1, 2, 3>>, LAMBDA e : e = Head(q')))
Selects(m) == n' = 2 /\ q' = SelectSeq(<<1, 2, 3, 2>>, LAMBDA e : e # n' /\ e # m)
Sorts == n' \in {0, 1} /\ q' = SortSeq(<<2, 3, 1>>, LAMBDA a, b : IF n' = 0 THEN a < b ELSE b < a)
Counts == n' \in 1..2 /\ q' = <<Cardinality({1, n'}), BagCardinality(BagOfAll(LAMBDA e : e + n', SetToBag({1, 2})))>>
Unset == n' = Len(SelectSeq(<<1>>, LAMBDA e : e = q')) /\ q' = <<>>
NoBoolean == n' = 1 /\ q' = SelectSeq(<<1>>, LAMBDA e : n')
Argument(f, g(_)) == n' = f /\ q' = SelectSeq(<<0, 1, 2>>, g)
Passes == Argument(Len(q) + 1, LAMBDA e : e < n') /\ n < 1
Asks == (ENABLED (n' = 2 /\ SelectSeq(<<1, 2>>, LAMBDA e : e = n') = <<2>>)) /\ UNCHANGED <<q, n>>
Instance == I!Step
InstanceAsks == I!Can /\ n' = 9 /\ UNCHANGED q
Pairs == q' = <<(1 :> 2) @@ (2 :> n), ToString(n)>> /\ n' = Len(ToString(q'))
Changes == [q' = Append(q, 7) /\ n' = n]_<<Len(q), n>>
Wrong == n' = Len(5) /\ q' = q
Next == (\E e \in 1..2 : Push(e)) \/ Pop \/ Choose2 \/ Picks \/ Selects(3) \/ Sorts \/ Counts \/ Unset \/ NoBoolean \/ Passes \/ Asks
        \/ Instance \/ InstanceAsks \/ Pairs \/ Changes \/ Wrong
====
