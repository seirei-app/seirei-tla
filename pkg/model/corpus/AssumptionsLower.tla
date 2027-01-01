-------------------------- MODULE AssumptionsLower --------------------------
EXTENDS Naturals
CONSTANT Lower
ASSUME LowerNamed == Lower
AXIOM FALSE
ASSUME Lower
endless[n \in Nat] == endless[n + 1]
=============================================================================
