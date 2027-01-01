-------------------------- MODULE SplitFailsInside ---------------------------
(* When TLC fails to split an operator, the actions that it has made so far *)
(* stay, and the whole operator becomes one more action. So Good is there   *)
(* twice, and each of its states too.                                       *)
EXTENDS Integers

VARIABLE x

Init == x = 0
Good(n) == x' = n
Bad(n) == Good(n) \/ 5
Worse == Good(2) \/ Bad(3)
Wrong(n, m) == Good(n) \/ \E i \in {1} : 5
Guarded(p) == Good(3) \/ p

Next == \/ Good(1)
        \/ Bad(1)
        \/ Worse
        \/ Wrong(1, 1 \div 0)
        \/ Wrong(1, 2)
        \/ Guarded(FALSE)
        \/ Guarded(7)
        \/ \E i \in 1..2 : Good(i) \/ 5
        \/ \E i \in Nat : Good(i)
        \/ \E i \in 5 : Good(i)
==============================================================================
