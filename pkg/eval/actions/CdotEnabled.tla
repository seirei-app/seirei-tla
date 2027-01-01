----------------------------- MODULE CdotEnabled -----------------------------
(* ENABLED of composed actions, in models where TLC follows the semantics   *)
(* of \cdot.                                                                *)
(* Each action has a second one after it, whose name ends in Means. It says *)
(* the same without \cdot, worked out by hand.                              *)
EXTENDS Integers

VARIABLES x, y

Init == x \in 0..1 /\ y = 0

Up == x' = x + 1 /\ UNCHANGED y
Double == x' = 2 * x /\ y' = y
Swap == x' = y /\ y' = x
Then(A, B) == A \cdot B
I == INSTANCE CdotTarget WITH u <- x, v <- y
Keep == UNCHANGED <<x, y>>

Can == ENABLED (Up \cdot (x = 1 /\ Up)) /\ Keep
CanMeans == x = 0 /\ Keep
Cannot == ~ENABLED (Up \cdot (x = 1 /\ Up)) /\ Keep
CannotMeans == x # 0 /\ Keep
Never == ENABLED (Up \cdot (x = 1 /\ x' = 1 /\ x' = 2)) /\ Keep
NeverMeans == FALSE /\ Keep
Chained == ENABLED (Up \cdot Up \cdot (x = 2 /\ Up)) /\ Keep
ChainedMeans == x = 0 /\ Keep
ChainedRight == ENABLED (Up \cdot (Up \cdot (x = 2 /\ Up))) /\ Keep
ChainedRightMeans == x = 0 /\ Keep
Later == ENABLED ((Up \cdot Up) /\ x' = 3) /\ Keep
LaterMeans == x = 1 /\ Keep
Search == ENABLED ((x' \in 0..3 /\ y' = y) \cdot (x = 2 + y /\ x' \in 0..x /\ x' > 1)) /\ Keep
SearchMeans == y \in {0, 1} /\ Keep
Silent == ENABLED ((x' = 1) \cdot (y' = x)) /\ Keep
SilentMeans == TRUE /\ Keep
Angle == ENABLED <<Up \cdot Up>>_x /\ Keep
AngleMeans == TRUE /\ Keep
Instance == I!CanCompose /\ Keep
InstanceMeans == x = 0 /\ Keep
InstanceOutside == ENABLED I!Composed /\ Keep
InstanceOutsideMeans == TRUE /\ Keep
InstancePart == I!CanPart /\ Keep
InstancePartMeans == TRUE /\ Keep
Primed == x < 2 /\ Up /\ (ENABLED (Up \cdot (x = 2 /\ Up)))'
PrimedMeans == x = 0 /\ x' = 1 /\ y' = y
Composed == ENABLED (Up \cdot (x = 1 /\ Up)) /\ (Up \cdot Up)
ComposedMeans == x = 0 /\ x' = 2 /\ y' = y

Next ==
  \/ Can \/ CanMeans
  \/ Cannot \/ CannotMeans
  \/ Never \/ NeverMeans
  \/ Chained \/ ChainedMeans
  \/ ChainedRight \/ ChainedRightMeans
  \/ Later \/ LaterMeans
  \/ Search \/ SearchMeans
  \/ Silent \/ SilentMeans
  \/ Angle \/ AngleMeans
  \/ Instance \/ InstanceMeans
  \/ InstanceOutside \/ InstanceOutsideMeans
  \/ InstancePart \/ InstancePartMeans
  \/ Primed \/ PrimedMeans
  \/ Composed \/ ComposedMeans
==============================================================================
