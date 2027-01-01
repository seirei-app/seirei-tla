---- MODULE RootProofLevels ----
VARIABLE x
THEOREM T == []x
<1>1. x
<1>2. ASSUME TRUE PROVE []x
<1>3. CASE TRUE
  <2> HAVE TRUE
  <2> QED
<1>4. PICK y \in {1} : []y
<1>5. TAKE z \in {1}
<1>6. x' = x
  <2> HAVE x
  <2> QED
<1> QED
THEOREM U == x
<1> HAVE x
<1> TAKE z \in {x}
<1> WITNESS x'
<1> CASE x'
<1> QED
====
