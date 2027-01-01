-------------------------- MODULE CopiesParameter ---------------------------
EXTENDS CopiesShared
CONSTANTS K, Op(_)
Kept == K
Used == Kept + Value
Apply == Op(K)
=============================================================================
