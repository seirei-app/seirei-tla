---- MODULE States ----
\* States that lack a value, that have no fingerprint, or whose variables are read too early.
EXTENDS Integers, TLC
VARIABLES x, y

Init == x = 0 /\ y = 0
InitWithoutY == x \in {0, 1}
InitWithoutAny == TRUE
InitSecondWithoutY == (x = 0 /\ y = 0) \/ x = 1
InitReadsY == x = y /\ y = 0
InitNat == x = 0 /\ y = {i \in Nat : i > 0}
InitNatFunction == x = 0 /\ y = [i \in Nat |-> i]
InitMixed == x \in {0, 1} /\ y = (IF x = 0 THEN 0 ELSE {1, "a"})
InitNatSet == x = 0 /\ y = Nat
InitLambda == x = 0 /\ y = {z \in {1, 2} : z = "a"}

Up == x < 3 /\ x' = x + 1 /\ y' = y
More == x < 3 /\ x' = x + 5 /\ y' = 7
Next == Up \/ More
WithoutY == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3) \/ More
WithoutYOnly == x' = x + 1
WithoutAny == x = 0
WithoutAnyTwo == (x = 0) \/ Up
ReadsY == x' = y' /\ y' = 0
ToNat == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3 /\ y' = {i \in Nat : i > 0}) \/ More
ToNatFunction == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3 /\ y' = [i \in Nat |-> i]) \/ More
ToMixed == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3 /\ y' = {1, "a"}) \/ More
ToLambda == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3 /\ y' = {z \in {1, 2} : z = "a"}) \/ More
ToNatSet == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3 /\ y' = Nat) \/ More
ToSubset == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3 /\ y' = SUBSET {1, 2}) \/ More
ToBigSubset == (x < 2 /\ Up) \/ (x = 2 /\ x' = 3 /\ y' = SUBSET (1..40)) \/ More

Cut == x # 3
CutStep == x' # 3
CutInit == x # 0
Fine == x < 100
NeverThree == x # 3
====
