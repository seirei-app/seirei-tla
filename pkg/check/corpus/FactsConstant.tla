---- MODULE FactsConstant ----
\* A fact in a definition that looks constant, and a register that a constant definition sets.
EXTENDS Integers, TLC
VARIABLE x

Limit == TLCGet("level") + 1
Counter == TLCGet("distinct")
StoresInDefinition == TLCSet(1, 5)
Stored == TLCGet(1)
Settings == TLCGet("config").worker
Specification == TLCGet("spec").variables

Init == x = 0
Next == x < 3 /\ x' = x + 1
UsesLimit == PrintT(<<"limit", x, Limit>>)
UsesCounter == PrintT(<<"counter", x, Counter>>)
UsesStored == PrintT(<<"stored", x, StoresInDefinition, Stored>>)
UsesSettings == PrintT(<<"settings", Settings, Specification>>)
====
