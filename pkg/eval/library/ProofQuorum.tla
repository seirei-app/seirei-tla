------------------------------ MODULE ProofQuorum -----------------------------
EXTENDS Integers, QuorumTheorems

E1 == QuorumSystem({1})
E2 == QuorumSystem({})
E3 == QuorumSystem({1, 2})
E4 == QuorumSystem({1, 2, 3})
E5 == {{1, 2}, {2, 3}, {1, 3}, {1, 2, 3}} \in QuorumSystem(1..3)
E6 == {{1}, {2}} \in QuorumSystem(1..2)
E7 == QuorumSystem(3)
===============================================================================
