----------------------------- MODULE CopiesDeep -----------------------------
EXTENDS CopiesShared
CONSTANT D
Twice(a) == a + a
Below == INSTANCE CopiesParameter WITH K <- D, Op <- Twice
=============================================================================
