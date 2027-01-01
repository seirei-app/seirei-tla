Ported from tlaplus/tlaplus: tlatools/org.lamport.tlatools/test/tla2sany/semantic/TestLevelChecking.java
MIT license, see THIRD-PARTY-NOTICES.md
---- MODULE RootRefused20 ----
CONSTANT c
VARIABLE x
op == ∀ v ∈ x' : □v
====
