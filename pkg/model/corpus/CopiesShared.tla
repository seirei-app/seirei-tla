---------------------------- MODULE CopiesShared ----------------------------
EXTENDS Naturals
LOCAL INSTANCE FiniteSets
Value == 1 + 0
UsesValue == Value + 1
Applied(a) == <<Value, a>>
Count == Cardinality({1, 2, 3})
=============================================================================
