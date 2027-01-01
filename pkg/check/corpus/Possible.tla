---- MODULE Possible ----
EXTENDS Integers, TLC, _Possible
VARIABLE x

Init == x = 0
Next == x' = (x + 1) % 3
Stop == x < 2 /\ x' = x + 1
Never == FALSE /\ x' = x
Twice == x' \in {(x + 1) % 3, x}

AtOne == x = 1
AtTwo == x = 2
AtFive == x = 5
Zero == x = 0
Around == x = 2 /\ x' = 0
Jump == x' = x + 2
Number == x + 1
Fails == 1 \div (x - 1) = 0
Yes == TRUE
Said == PrintT(<<"asked", x>>) /\ x = 1
Level == TLCGet("level") = 3
StepLevel == TLCGet("level")' = 3

Counted == PrintT(_Counts) /\ PrintT(TLCGet("all:named"))
Register == PrintT(ToString(TLCGet("s:_possible")))
Checked == /\ _CheckName("AtOne")
           /\ _CheckName("AtFive")
Shown == _PrintCounts
Early == x < 2
InInvariant == PrintT(<<x, _Counts>>)
Small == x < 2
Negative == x < 0
OwnTrack == _Track(x = 1, "own")
====
