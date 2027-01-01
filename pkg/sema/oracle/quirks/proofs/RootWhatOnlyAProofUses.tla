---- MODULE RootWhatOnlyAProofUses ----
VARIABLE x
I == INSTANCE AppliesUnderEnabled WITH u <- x, v <- x
K == INSTANCE Pair WITH u <- x
A == LET J == INSTANCE Pair WITH u <- {x} IN J!Op
B == A!:
THEOREM T == TRUE
<1>1 I!Op(LAMBDA a : a' = 1)
<1>2 TRUE BY B!1!J!Op!2
<1> DEFINE Here == INSTANCE RecursiveEnabled WITH u <- x, v <- x
<1> DEFINE L(u(_)) == LET N == INSTANCE Pair IN u(1)
<1> QED BY Here!Can
USE I!Op(LAMBDA a : a' = 1)
====
