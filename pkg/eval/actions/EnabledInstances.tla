-------------------------- MODULE EnabledInstances ---------------------------
(* ENABLED inside an INSTANCE binds the variables of the instantiated       *)
(* module. With u <- x and v <- x, ENABLED (u' = 1 /\ v' = 2) is true. With *)
(* S!Differ under an ENABLED of this module, both are x', and it is false.  *)
EXTENDS Integers

VARIABLES x, y, question, result
vars == <<x, y>>

Init == x \in 0..1 /\ y = 0 /\ question = 0 /\ result = FALSE

I == INSTANCE EnabledTarget WITH u <- x, v <- y, K <- 1
S == INSTANCE EnabledTarget WITH u <- x, v <- x, K <- 1
E == INSTANCE EnabledTarget WITH u <- x + y, v <- x - y, K <- 1
C == INSTANCE EnabledTarget WITH u <- 0, v <- x, K <- 1
P(w) == INSTANCE EnabledTarget WITH u <- w, v <- w, K <- 1
N == INSTANCE EnabledMiddle WITH p <- x, q <- x + 1

(* One action for each question, and only in the first states. *)
Ask(number, answer) == question = 0 /\ question' = number /\ result' = answer /\ UNCHANGED vars

Next ==
  \/ Ask(1, I!CanDiffer)
  \/ Ask(2, I!CanReach)
  \/ Ask(3, I!CanKeep)
  \/ Ask(4, I!CanSearch)
  \/ Ask(5, I!CanCompare)
  \/ Ask(6, I!CanStep)
  \/ Ask(7, I!CanBox)
  \/ Ask(8, I!CanGuard(1))
  \/ Ask(9, I!CanExist)
  \/ Ask(10, S!CanDiffer)
  \/ Ask(11, S!CanReach)
  \/ Ask(12, S!CanKeep)
  \/ Ask(13, S!CanSearch)
  \/ Ask(14, S!CanCompare)
  \/ Ask(15, S!CanStep)
  \/ Ask(16, S!CanBox)
  \/ Ask(17, S!CanGuard(1))
  \/ Ask(18, S!CanExist)
  \/ Ask(19, E!CanDiffer)
  \/ Ask(20, E!CanReach)
  \/ Ask(21, E!CanKeep)
  \/ Ask(22, E!CanSearch)
  \/ Ask(23, E!CanCompare)
  \/ Ask(24, E!CanStep)
  \/ Ask(25, E!CanBox)
  \/ Ask(26, E!CanGuard(1))
  \/ Ask(27, E!CanExist)
  \/ Ask(28, C!CanDiffer)
  \/ Ask(29, C!CanReach)
  \/ Ask(30, C!CanKeep)
  \/ Ask(31, C!CanSearch)
  \/ Ask(32, C!CanCompare)
  \/ Ask(33, C!CanStep)
  \/ Ask(34, C!CanBox)
  \/ Ask(35, C!CanGuard(1))
  \/ Ask(36, C!CanExist)
  \/ Ask(37, N!I!CanDiffer)
  \/ Ask(38, N!I!CanSearch)
  \/ Ask(39, P(x)!CanDiffer)
  \/ Ask(40, P(x)!CanStep)
  \/ Ask(41, ~I!CanKeep)
  \/ Ask(42, ENABLED I!Differ)
  \/ Ask(43, ENABLED S!Differ)
  \/ Ask(44, ENABLED I!Reached)
  \/ Ask(45, ENABLED S!Kept)
  \/ Ask(46, ENABLED I!Searched)
  \/ Ask(47, ENABLED S!Searched)
  \/ Ask(48, ENABLED I!Move)
  \/ Ask(49, ENABLED I!Differ /\ x = 1)
  \/ question = 0 /\ I!Move /\ y' = 5 /\ UNCHANGED <<question, result>>
==============================================================================
