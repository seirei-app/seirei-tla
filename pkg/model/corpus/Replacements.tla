---------------------------- MODULE Replacements ----------------------------
(* What `C <- D` and `D = 1` do to constants and definitions of the root module. *)
EXTENDS ReplacementsLibrary

CONSTANTS C, E, F(_), Plus(_, _)
VARIABLE x

Spec == x = 0 /\ [][x' = x]_x
Apply(Op(_), a) == Op(a)
Combine(Op(_, _), a, b) == Op(a, b)

Five == 5
Six == 6
UsesFive == Five + 1
Seven == 3 + 4
Name == "name"
Double(a) == a + a
Triple(a) == a + a + a
UsesDouble == Double(10)
Times(a, b) == a * b
Reads == x
ReadsArgument(a) == a + x
Failing == 1 + "a"
Endless == Seq({1})
Infinite == Nat
RECURSIVE Count(_)
Count(n) == IF n = 0 THEN 0 ELSE Count(n - 1)
FiveAndOne == Five + 1
LOCAL Hidden == 8
Other == INSTANCE ReplacementsTarget WITH K <- 9
Another(k) == INSTANCE ReplacementsTarget WITH K <- k

Show == \A shown \in {<<1, C>>, <<2, E>>, <<3, F(1)>>, <<4, Plus(3, 4)>>, <<5, Apply(F, 2)>>,
                      <<6, Combine(Plus, 5, 6)>>, <<7, Five>>, <<8, UsesFive>>, <<9, Double(4)>>,
                      <<10, UsesDouble>>, <<11, Library>>, <<12, UsesLibrary>>,
                      <<13, Other!Kept>>, <<14, Other!Sum(1)>>, <<15, Another(8)!Kept>>, <<16, Another(8)!Sum(1)>>} : [](x # shown)

THEOREM Theorem == C = C
ASSUME Assumption == TRUE
=============================================================================
