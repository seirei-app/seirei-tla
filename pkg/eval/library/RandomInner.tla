------------------------------ MODULE RandomInner ------------------------------
EXTENDS Integers

(* TLC replaces the operators of a module in a file by its name. It leaves those of an inner module alone. *)
----------------------------- MODULE Randomization -----------------------------
RandomSubset(k, S) == <<k, S>>
================================================================================
------------------------------- MODULE Sequences -------------------------------
Len(s) == <<"own", s>>
================================================================================
INSTANCE Randomization
INSTANCE Sequences

E1 == RandomSubset(1, {2})
E2 == RandomSubset("a", 3)
E3 == Len(<<1>>)
================================================================================
