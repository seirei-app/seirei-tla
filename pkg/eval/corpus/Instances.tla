-------------------------- MODULE Instances --------------------------
(* Definitions that come from an INSTANCE, with and without parameters. *)
EXTENDS Integers

VARIABLES level, other
Value_level == 4
Value_other == [deep |-> 9]
Init == /\ level = Value_level
        /\ other = Value_other
Next == UNCHANGED <<level, other>>

Boom == 1 \div 0
Plus(x, y) == x + y
Three == INSTANCE InstanceTarget WITH Size <- 3, Combine <- Plus
Of(n) == INSTANCE InstanceTarget WITH Size <- n, Combine <- LAMBDA x, y : x * y, level <- other.deep
Broken == INSTANCE InstanceTarget WITH Size <- Boom, Combine <- -
Text == INSTANCE InstanceTarget WITH Size <- "text", Combine <- Plus

----------------------------- MODULE Inner -----------------------------
CONSTANT c
Twice == c + c
Pair(x) == <<c, x>>
=======================================================================
In(c) == INSTANCE Inner
InFixed == INSTANCE Inner WITH c <- level

EBigger == Three!Bigger
EJoined == Three!Joined(10)
ELevel == Three!Level
ELevelPlus == Three!LevelPlus(1)
ETable == Three!Table
EShape == Three!Shape
EChoice == Three!Choice
EDown == Three!Down(5)
ELetInside == Three!LetInside
EHidden == Three!Hidden

EOfBigger == Of(7)!Bigger
EOfJoined == Of(7)!Joined(3)
EOfLevel == Of(1)!Level
EOfLevelPlus == Of(1)!LevelPlus(1)
EOfShape == Of(2)!Shape
EOfInMap == {Of(n)!Bigger : n \in 1..3}
EOfUnusedFails == Of(Boom)!Unused
EOfFails == Of(Boom)!Bigger
EOfDown == Of(6)!Down(2)

EBrokenUnused == Broken!Unused
EBrokenUsed == Broken!Bigger
EBrokenJoined == Broken!Joined(1)
ETextBigger == Text!Bigger
ETextWrong == Text!Wrong
ETextShape == Text!Shape

EInner == In(5)!Twice
EInnerPair == In(5)!Pair(6)
EInnerFixed == InFixed!Twice
EInnerFails == In(Boom)!Pair(6)
EOperatorArgument == LET Twice(F(_), x) == F(F(x)) IN Twice(Three!LevelPlus, 0)
EFact == Three!SizeFact
EFactLevel == Three!LevelFact
EOfFact == Of(1)!SizeFact
=======================================================================
