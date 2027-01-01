---- MODULE RootFacts ----
EXTENDS Naturals
CONSTANT C
ASSUME A == C \in Nat
AXIOM B == TRUE
THEOREM T == ASSUME NEW a \in Nat, a = 1 PROVE a = C
  BY A, B, C = C, (A), A /\ B
Plus(a, b) == a + b
I(x) == INSTANCE Library WITH K <- x
J == INSTANCE Library WITH K <- 1
THEOREM V == TRUE
  BY ONLY A, T, MODULE Naturals, MODULE RootFacts, I(1)!Fact, J, MODULE Library, A!1 DEF Plus, I, I!Op, A, MODULE Library
USE A, MODULE Naturals DEF Plus
HIDE A DEF Plus
HIDE MODULE Naturals, T
====
