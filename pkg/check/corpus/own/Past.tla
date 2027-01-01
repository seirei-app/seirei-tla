---- MODULE Past ----
EXTENDS Integers, Sequences, TLC, TLCExt
VARIABLES x, y

Init == x \in {0, 10} /\ y = {2, 1}
Up == x' = x + 1 /\ y' = {x, x - 1}
Back == x = 2 /\ x' = 0 /\ UNCHANGED y
Next == x % 10 < 3 /\ (Up \/ Back)

(* TLC gives another value when it evaluates Trace for the second time in one state, and generates the next states again
   for it, with everything that they print. So each formula has it once, and Next prints nothing. *)
Of(t) == [i \in DOMAIN t |-> t[i].x]
Numbers == Of(Trace)
NextNumbers == Of(Trace')
Say(where) == PrintT(<<where, TLCGet("level"), Numbers>>)
SayStep(where) == PrintT(<<where, TLCGet("level"), NextNumbers>>)

Whole == PrintT(Trace)
Text == PrintT(ToString(Trace))
InInvariant == Say("invariant")
InConstraint == Say("constraint")
InActionConstraint == SayStep("action constraint")
InProperty == [][SayStep("property")]_x
Cut == Say("cut") /\ x < 2
CutStep == SayStep("cut step") /\ x' < 2
Small == x < 2
SayingNext == Next /\ Len(Trace') = TLCGet("level") + 1
SayingBefore == x % 10 < 3 /\ x' = x + 1 /\ y' = {Len(Trace), x}
NoNext == FALSE /\ UNCHANGED <<x, y>>
HalfNext == x < 2 /\ x' = x + 1 /\ PrintT(Trace') /\ y' = y
SayingInit == Init /\ Say("init")
HalfInit == x = 0 /\ PrintT(Trace) /\ y = {}
NoInit == PrintT(Trace) /\ Init
InEnabled == ENABLED (Next /\ SayStep("enabled")) \/ TRUE
Short == Len(Trace) < 3
ShortWithState == Len(Trace) < 3 \/ x # 2
ShortInit == Len(Trace) < 1
NoThird == x # 2
NoStep == [][x' # 3]_x
Shown == [n |-> x, past |-> Trace]
ShownNext == [n |-> x, next |-> NextNumbers]
Text2 == ToString(Trace)
ShownText == [text |-> Text2]
After == Say("after")
Distance == TLCGet("level") = Len(Trace)
====
