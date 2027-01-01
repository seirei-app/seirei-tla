---- MODULE Export ----
EXTENDS Integers, Sequences, TLC, TLCExt
CONSTANT m
VARIABLES x, y

Init == x = 0 /\ y = [a |-> {m}, b |-> <<"s", TRUE>>]
Up(n) == x' = x + n /\ y' = [y EXCEPT !.a = @ \cup {n}]
Again == x = 1 /\ x' = x + 1 /\ UNCHANGED y
Next == x < 3 /\ ((\E n \in {1} : Up(n)) \/ Again)
Small == x < 2
(* It is no constant, so that TLC does not evaluate it before the file is there. *)
Exported == CounterExample.state # {}
====
