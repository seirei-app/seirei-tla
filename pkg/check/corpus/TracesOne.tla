---- MODULE TracesOne ----
\* One variable, whose value can take several lines.
EXTENDS Integers, Sequences
VARIABLE state

Long(n) == [i \in 1..n |-> "a text that is long enough to break the line"]
Init == state = [number |-> 0, texts |-> <<>>]
Next == /\ state.number < 5
        /\ state' = [number |-> state.number + 1, texts |-> Long(state.number + 1)]
Short == state.number < 3
Same == state
Whole == [state |-> state]
====
