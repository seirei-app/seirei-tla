Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test/tla2sany/semantic/TestLevelChecking.java
MIT license, see THIRD-PARTY-NOTICES.md
---- MODULE RootAccepted ----
CONSTANT c
VARIABLE x
op1 == \neg c
op2 == c.foo
op3 == []c
op4 == □c
op5 == <>c
op6 == ◇c
op7 == []x
op8 == □x
op9 == <>x
op10 == ◇x
op11 == [][c]_x
op12 == □[c]_x
op13 == <><<c>>_x
op14 == ◇⟨c⟩_x
op15 == c ~> c
op16 == c ↝ c
op17 == c -+-> c
op18 == c ⇸ c
op19 == c /\ c
op20 == c ∧ c
op21 == x /\ c
op22 == x ∧ c
op23 == []c /\ c
op24 == □c ∧ c
op25 == c /\ x'
op26 == c ∧ x'
op27 == ∀ v ∈ c  : v
op28 == ∃ v ∈ x  : v
op29 == ∀ v ∈ x' : v
op30 == ∃ v ∈ x  : □v
====
