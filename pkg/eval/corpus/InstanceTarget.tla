------------------------ MODULE InstanceTarget ------------------------
(* What module Instances instantiates.                                  *)
LOCAL INSTANCE Integers
CONSTANTS Size, Combine(_, _)
VARIABLE level

Hidden == 1 \div 0
Bigger == Size + 1
Joined(x) == Combine(x, Size)
Level == level
LevelPlus(x) == level + x
Table == [i \in 1..Size |-> i]
Shape == [size |-> Size, level |-> level]
Choice == CHOOSE i \in 1..Size : TRUE
Unused == IF TRUE THEN 1 ELSE Size
Wrong == Size /\ TRUE
RECURSIVE Down(_)
Down(n) == IF n = 0 THEN Size ELSE Down(n - 1)
LetInside == LET y == Size * 2 IN y + level
ASSUME SizeFact == Size = Size
THEOREM LevelFact == level = level
=======================================================================
