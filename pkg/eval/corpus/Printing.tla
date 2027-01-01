--------------------------- MODULE Printing ---------------------------
(* The text of values. TLC normalizes a constant definition when it     *)
(* starts, so a record prints in another order through its name.        *)
EXTENDS Integers

Record == [zeta |-> 1, alpha |-> 2]
Nested == <<[zeta |-> 1, alpha |-> [beta |-> 1, zeta |-> 2]]>>
Function == [x \in {"zeta", "alpha"} |-> 1]
Sets == {{2, 1}, {3}}
Parameter(x) == [alpha |-> x, zeta |-> 1]
Changed == [Record EXCEPT !.alpha = 3]
First == "alpha"

ERecord == [alpha |-> 2, zeta |-> 1]
ERecordNamed == Record
ERecordReversed == [zeta |-> 1, alpha |-> 2]
ENestedNamed == Nested
ENested == <<[alpha |-> [zeta |-> 2, beta |-> 1], zeta |-> 1]>>
EFunctionNamed == Function
EFunction == [x \in {"alpha", "zeta"} |-> 1]
EParameter == Parameter(1)
EParameterInSet == {Parameter(1)}
EChangedNamed == Changed
EChanged == [[alpha |-> 2, zeta |-> 1] EXCEPT !.alpha = 3]
ERecordInRecord == [alpha |-> Record, beta |-> [alpha |-> 1, zeta |-> 2]]
ERecordCompared == LET r == [alpha |-> 2, zeta |-> 1] IN IF r = Record THEN r ELSE 0
ERecordInSet == CHOOSE r \in {[alpha |-> 2, zeta |-> 1]} : TRUE
ERecordFromLet == LET r == [alpha |-> 2, zeta |-> 1] IN <<r, r>>
ERecordDomain == DOMAIN [alpha |-> 2, zeta |-> 1]
ERecordSet == [beta : {1}, alpha : {2}, zeta : {3}]
ERecordOfNat == [beta : Nat, alpha : {2}]

ENumber == 5
ENegative == -5
ENegativeTuple == <<-1, -2>>
ENegativeRange == -3..-1
EString == "text"
EStringQuoted == "say \"hi\" \\ there"
EStringTab == "a\tb\nc"
EEmptyString == ""
ETuple == <<1, "a", TRUE, <<>>, {}>>
ESet == {<<2, 1>>, <<1, 2>>}
ESetOfSets == {{}, {{}}, {{{}}}}
ERangeInSet == {1..3, 5..6, 2..1}
EFunctionPairs == [x \in {<<1, 2>>, <<2, 1>>} |-> x]
EFunctionKeys == [x \in {"one two", "x"} |-> 1]
EFunctionKeysIdentifiers == [x \in {"a_1", "x"} |-> 1]
EFunctionKeyNumber == [x \in {"1", "x"} |-> 1]
EFunctionNegativeKeys == [x \in {-1, 2} |-> x]
EFunctionNested == [x \in {5, 7} |-> [y \in {5, 7} |-> x + y]]
EFunctionOfSets == [x \in {{1}, {2}} |-> x]
ESequenceOfRecords == <<[a |-> 1], [b |-> <<>>]>>
ELongTuple == [x \in 1..40 |-> x * 1000]
ELongRecord == [first |-> "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", second |-> "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb", third |-> 3]
ELongInMessage == [first |-> "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", second |-> "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"].third
ELargeRange == 1..100000000
ELargeRangeInTuple == <<1..100000000>>
EBooleans == <<TRUE, FALSE>>
ENestedEmpty == <<<<>>, [x \in {} |-> x], {}>>
EProductLazy == Nat \X Nat \X {1}
EProductNested == (Nat \X Nat) \X {1}
ECupLazy == Nat \cup Int \cup {1}
EDiffLazy == (Nat \ {1}) \ {2}
ECapLazy == (Nat \cap Int) \cap STRING
EUnionLazy == UNION {Nat, {1}}
EFunctionSetLazy == [Nat -> [Nat -> Int]]
EFilterLazy == {x \in Nat : x > 1}
EFilterLazyLong == {x \in Nat : /\ x > 1
                                /\ x < 5}
EPowerLazy == SUBSET SUBSET Nat
EPowerLarge == SUBSET (1..40)
EFunctionSetLarge == [1..20 -> 1..20]
=======================================================================
