---- MODULE EffectPrints ----
(* What `Print` and `PrintT` write comes in the order of the states. An assertion that fails ends the action. *)
EXTENDS Integers, TLC, Sequences
VARIABLES x, y
Said == PrintT("constant")
Id(a) == a
Init == PrintT("start") /\ x \in {2, 1} /\ PrintT(x) /\ y = Print(<<x>>, 0) /\ PrintT("end")
Steps == PrintT(<<"from", x>>) /\ x' \in 1..2 /\ PrintT(<<"to", x'>>) /\ y' = Print(x', 5) /\ PrintT(y')
Either == ((PrintT("left") /\ x' = 1) \/ (PrintT("right") /\ x' = 2)) /\ y' = 1 /\ PrintT("both")
Constant == Said /\ x' = 1 /\ y' = 1 /\ Said
InLet == LET p == PrintT("let") IN p /\ p /\ x' = 1 /\ p /\ y' = 1 /\ p
InArgument(p) == p /\ p /\ x' = 1 /\ p /\ y' = 1 /\ p
Argument == x = 1 /\ InArgument(PrintT(<<"argument", x>>))
Passes == x = 1 /\ LET p == PrintT("passed") IN InArgument(p)
Nobody == x = 1 /\ LET p == PrintT("nobody") IN x' = 1 /\ y' = 1
Asserts == x = 1 /\ x' \in 1..3 /\ Assert(x' < 3, <<"failed for", x'>>) /\ y' = 1
AssertsLate == x = 1 /\ x' \in 1..3 /\ y' = 1 /\ PrintT(x') /\ Assert(x' < 2, "late")
Chosen == x = 1 /\ x' = (CHOOSE i \in 1..3 : PrintT(i) /\ i = 2) /\ y' = 1
InMessage == x = 1 /\ x' = 1 /\ Assert(FALSE, {s \in SUBSET {1} : PrintT(s)})
OfStrings == x = 1 /\ PrintT("ab" \o ToString(x)) /\ x' = 1 /\ y' = 1
Asks == x = 1 /\ (ENABLED (PrintT("enabled") /\ x' \in 1..2 /\ PrintT(x') /\ x' = 2)) /\ x' = 1 /\ y' = 1
AsksWrong == x = 1 /\ (ENABLED (x' = 1 /\ Assert(x' = 2, "inside"))) /\ x' = 1 /\ y' = 1
Undefined == x = 1 /\ x' = 1 /\ PrintT(y') /\ y' = 1
NotComplete == x = 1 /\ PrintT("half") /\ x' = 1
Empty == x = 1 /\ x' = TLCGet(77) /\ y' = 1
WrongRegister == x = 1 /\ x' = 1 /\ TLCSet(-1, 1) /\ y' = 1
NoBoolean == x = 1 /\ (x' = 1 => Print("value", 3)) /\ y' = 1
Next == Steps \/ Either \/ Constant \/ InLet \/ Argument \/ Passes \/ Nobody \/ Asserts \/ AssertsLate \/ Chosen \/ InMessage
        \/ OfStrings \/ Asks \/ AsksWrong \/ Undefined \/ NotComplete \/ Empty \/ WrongRegister \/ NoBoolean
====
