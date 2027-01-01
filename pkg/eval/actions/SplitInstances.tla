--------------------------- MODULE SplitInstances ----------------------------
(* The actions that TLC makes of an INSTANCE. One with a substitution is    *)
(* one action, at the body of its definition, whatever that body is.        *)
EXTENDS Integers

VARIABLES x, y

Init == x = 0 /\ y = 1

I == INSTANCE InstanceTarget WITH u <- x, v <- y, K <- 1
J(k) == INSTANCE InstanceTarget WITH u <- y, v <- x, K <- k
V(w) == INSTANCE InstanceTarget WITH u <- w, v <- y, K <- 1
Same == INSTANCE InstanceTarget WITH u <- x, v <- x, K <- 0
Plain == INSTANCE InstancePlain
O == INSTANCE InstanceMiddle WITH p <- x, q <- y, M <- 1
INSTANCE InstanceMiddle WITH p <- y, q <- x, M <- 0
Renamed == I!Flip
Keep == UNCHANGED y

Next ==
  \/ I!Next
  \/ I!Flip
  \/ I!Copy \/ I!Count
  \/ I!Set(0, 1)
  \/ I!Set(x, 1)
  \/ I!Pick
  \/ I!PickState
  \/ I!Box
  \/ TRUE /\ I!Moves
  \/ (ENABLED (I!Moves /\ x = 0)) /\ J(1)!Flip
  \/ Renamed
  \/ J(1)!Flip
  \/ J(0)!Pick
  \/ J(0)!Set(1, 0)
  \/ V(x)!Flip
  \/ V(x)!Set(0, 0)
  \/ \E k \in 0..1 : J(k)!Set(k, 1)
  \/ \E k \in 0..1 : J(k)!Count
  \/ \E k \in {x} : J(k)!Pick
  \/ Same!Flip /\ Keep
  \/ Same!Count /\ Keep
  \/ Plain!To(x, 1) /\ UNCHANGED y
  \/ Plain!Either(x, y)
  \/ \E i \in Plain!Numbers : x' = i /\ y' = i
  \/ O!Step
  \/ O!Swap
  \/ O!Both
  \/ O!Inner!Flip
  \/ O!At(0)!Flip
  \/ O!At(1)!Set(0, 1)
  \/ Step
  \/ Swap
  \/ Both
  \/ Inner!Flip
  \/ At(1)!Set(0, 0)
==============================================================================
