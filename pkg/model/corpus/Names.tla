------------------------------- MODULE Names --------------------------------
(* One table holds every name, and the later writer wins: first the constants, then the definitions, then the
   Java operators of every loaded module. NamesHidden loads FiniteSets and TLC, but the root does not see them. *)
EXTENDS Naturals

CONSTANTS C, Len
VARIABLE x

Spec == x = 0 /\ [][x' = x]_x
Own == 1 + 1
Any == x = 0
Cardinality(a) == 100
IsFiniteSet(a) == x = 0
Head == 7 + 0
LOCAL Hidden == INSTANCE NamesHidden

UsesCardinality == Cardinality({1})
Show == \A shown \in {<<1, C>>, <<2, Len>>, <<3, UsesCardinality>>, <<4, Head>>, <<5, Own>>} : [](x # shown)
Seen == x = 0 /\ Any
=============================================================================
