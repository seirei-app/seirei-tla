-------------------------- MODULE NextErrorOverflow --------------------------
(* A recursion without end.                                                 *)
EXTENDS Integers

VARIABLE x
RECURSIVE Loop(_)
Loop(n) == 1 + Loop(n + 1)

Init == x = 0
Next == TRUE /\ (x' = Loop(0))
==============================================================================
