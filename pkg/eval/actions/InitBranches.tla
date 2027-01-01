----------------------------- MODULE InitBranches -----------------------------
(* The order of initial states behind every construct that Init can hold.     *)
EXTENDS Integers

CONSTANTS Yes, No
VARIABLES x, y

At(a, b) == x = a /\ y = b
Chosen[i \in Nat] == x = i /\ y = 70
OnlyTests[i \in 1..3] == i > 1
Table == [i \in {1, 2} |-> i = 2]
True == TRUE
RECURSIVE Down(_)
Down(n) == IF n = 0 THEN FALSE ELSE At(100 + n, 1) \/ Down(n - 1)
Apply(F(_, _), a) == F(a, a)
Join(Op(_, _), a, b) == Op(a, b)
THEOREM Named == x = 150 /\ y = 1
Labelled == lab :: x = 160 /\ y = 1

Init ==
  \/ \/ At(1, 1)
     \/ At(1, 2)
     \/ At(1, 1)
  \/ \E i \in {3, 2}, j \in 1..2 : At(i, j)
  \/ \E i, j \in 4..5 : i < j /\ At(i, j)
  \/ \E <<i, j>> \in {<<7, 1>>, <<6, 2>>} : At(i, j)
  \/ \E i \in {} : At(i, i)
  \/ \E i \in 1..2, j \in {} : At(i, j)
  \/ /\ \A i \in {} : FALSE
     /\ At(8, 1)
  \/ \A i \in {1, 2, 3} : IF i = 1 THEN x \in {10, 11, 12} ELSE IF i = 3 THEN y = x + 1 ELSE y # 12
  \/ \A i \in 1..2, j \in 1..2 : x = 13 /\ y = 13
  \/ IF Yes THEN At(20, 1) ELSE At(20, 2)
  \/ IF No THEN At(21, 1) ELSE At(21, 2)
  \/ x = 22 /\ IF x = 22 THEN y \in {1, 2} ELSE y = 3
  \/ CASE Yes -> At(30, 1) [] 1 = 1 -> At(30, 2)
  \/ CASE No -> At(31, 1) [] Yes -> At(31, 2) [] OTHER -> At(31, 3)
  \/ CASE No -> At(32, 1) [] 1 = 2 -> At(32, 2) [] OTHER -> At(32, 3)
  \/ (Yes => x = 40) /\ y = 1
  \/ (No => x = 41) /\ At(42, 1)
  \/ x = 43 /\ y = 1 /\ (x = 43 => y = 2)
  \/ x = 43 /\ y = 2 /\ (x = 44 => y = 3)
  \/ LET a == 50
         B(b) == a + b IN At(B(1), a)
  \/ Yes /\ True /\ ~No /\ At(51, 1)
  \/ No /\ At(52, 1)
  \/ \E i \in 1..3 : Chosen[i]
  \/ OnlyTests[1] /\ At(71, 1)
  \/ OnlyTests[2] /\ At(71, 2)
  \/ \E i \in 1..2 : Table[i] /\ At(72, i)
  \/ [i \in Nat |-> x = i /\ y = 73][2]
  \/ [[i \in Nat |-> i = 1 \/ (x = i /\ y = 74)] EXCEPT ![1] = Yes][2]
  \/ At(75, 1) /\ [[i \in Nat |-> i = 1] EXCEPT ![1] = Yes][1]
  \/ Down(3)
  \/ Apply(At, 120)
  \/ Apply(LAMBDA a, b : At(a + 1, b), 120)
  \/ Named
  \/ Labelled
  \/ Labelled!lab
  \/ At(170, 1)!:
  \/ Join(\/, At(171, 1), At(171, 2))
  \/ Join(=, x, 172) /\ Join(\in, y, {1, 2})
  \/ Join(/\, x \in {173, 174}, y = x)
  \/ x = 190 /\ (LET p == x = 190 IN (p <=> TRUE) /\ p /\ y = 1)
  \/ At(180, 1) /\ (x = 180 \/ y = 1)
  \/ x = 181 /\ (x = 181 \/ x = 181) /\ y = 1
  \/ At(182, 1) /\ (\E i \in 1..3 : i < 3)
  \/ x = 183 /\ (\E i \in 1..3 : i < 3) /\ y = 1

Next == UNCHANGED <<x, y>>
===============================================================================
