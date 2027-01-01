---------------------------- MODULE InitErrorSort ----------------------------
(* A value that TLC cannot sort, so it has no fingerprint.                  *)
EXTENDS Integers

VARIABLES x, y

Init == \/ x = 1 /\ y = 1
        \/ x = {<<1>>, <<"a">>} /\ y = 2

Next == UNCHANGED <<x, y>>
==============================================================================
