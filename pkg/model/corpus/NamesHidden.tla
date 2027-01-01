---------------------------- MODULE NamesHidden -----------------------------
LOCAL INSTANCE FiniteSets
LOCAL INSTANCE Sequences
LOCAL INSTANCE TLC
Two == Cardinality({1, 2})
Same == Len(<<1, 2, 3>>)
=============================================================================
