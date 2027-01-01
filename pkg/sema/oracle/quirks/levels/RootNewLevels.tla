---- MODULE RootNewLevels ----
EXTENDS Naturals
CONSTANT C
VARIABLE x
THEOREM T == ASSUME NEW c \in {x}, NEW CONSTANT d, NEW VARIABLE v, NEW STATE s, STATE t,
  NEW ACTION A, ACTION B(_), NEW TEMPORAL F, TEMPORAL G(_), NEW P(_), CONSTANT e \in Nat,
  v' = c + d, A, B(v), P(e), s' = t, ASSUME NEW c2 PROVE c2 = c
  PROVE F /\ G(x) /\ C
THEOREM U == ASSUME NEW STATE s PROVE s' = C
====
