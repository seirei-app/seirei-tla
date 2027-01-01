---- MODULE RootPathsIntoSteps ----
EXTENDS Naturals
CONSTANT C
THEOREM T == C = 1 => C = 1
<1>1. C = 1 /\ C = 2 OBVIOUS
<1>2. CASE C = 1 + 2
  OBVIOUS
<1>3. HAVE C = <<1>>
<1>4. PICK x \in {1} : x = C OBVIOUS
<1>5. SUFFICES C = 5 OBVIOUS
<1>6. lab :: C = 6 OBVIOUS
<1>7. <1>1!1 /\ <1>2!1!2 = 3 /\ <1>3!1 /\ <1>4!1 = {1} /\ <1>4!(2) /\ <1>5!1!1 = C /\ <1>6!lab BY <1>1!2
<1> QED
====
