---- MODULE TlcOperators ----
(* The operators of TLC, which it has in Java. An answer also holds what a case prints. *)
EXTENDS Integers, Sequences, TLC
CONSTANTS m1, m2
VARIABLE x
Value_x == 7
Init == x = Value_x
Next == UNCHANGED x

Above == {n \in Nat : n > 3}
Record == [zeta |-> 1, alpha |-> {3, 1, 3}]
Start == TLCSet(7, 70) /\ TLCSet("s:start", <<1, 2>>)
Chosen == RandomElement(1..1000)
Later == RandomElement(1..1000)
Pass(v) == TLCEval(v)
Read(i) == TLCGet(i)
Add(a, b) == a + b
Before(Op(_, _), s) == SortSeq(s, Op)

EPrint1 == Print("x", {2, 1, 1})
EPrint2 == Print(<<1, [zeta |-> 1, alpha |-> 2]>>, [zeta |-> 1, alpha |-> 2])
EPrint3 == Print({1, "a"}, 1)
EPrint4 == Print(1, Above)
EPrint5 == Print(1, 1 \div 0)
EPrint6 == Print("a", Print("b", 3))
EPrint7 == Print(x, x + 1)
EPrint8 == LET r == [zeta |-> 1, alpha |-> 2] IN <<Print(r, r), r>>
EPrint9 == LET r == [zeta |-> 1, alpha |-> 2] IN <<Print({r}, {r}), r>>

EPrintT1 == PrintT(<<"a", 3>>)
EPrintT2 == PrintT([i \in 1..40 |-> i * 1000])
EPrintT3 == PrintT({1, "a"})
EPrintT4 == PrintT(Above)
EPrintT5 == \A i \in 1..3 : PrintT(i)
EPrintT6 == PrintT("line\nbreak")
EPrintT7 == PrintT([n \in Nat |-> 1 \div 0])
EPrintT8 == IF PrintT("yes") THEN 1 \div 0 ELSE 2
EPrintT9 == PrintT(m1) /\ PrintT(Nat) /\ PrintT(Any)
EPrintT10 == PrintT("a" \o "b")
EPrintT11 == PrintT({2, 1}) = TRUE
EPrintT12 == PrintT(SUBSET (1..9))
EPrintT13 == PrintT([SUBSET {1} -> {1, "a"}])
EPrintT14 == PrintT(Nat \cup {1})

EToString1 == ToString(<<{2, 1, 1}, [zeta |-> 1, alpha |-> 2]>>)
EToString2 == ToString("quote \" end")
EToString3 == ToString(5) \o "!"
EToString4 == ToString(Above)
EToString5 == ToString({1, "a"})
EToString6 == ToString([n \in Nat |-> 1 \div 0])
EToString7 == ToString(Nat)
EToString8 == ToString([i \in 1..60 |-> i])
EToString9 == ToString(SUBSET Nat)
EToString10 == ToString(Nat \cup {1})
EToString11 == ToString([Nat -> {1}])
EToString12 == ToString([a : Nat])
EToString13 == ToString(Nat \X {1})
EToString14 == ToString(<<[n \in SUBSET {1} |-> 1 \div 0]>>)
EToString15 == ToString(TRUE) = "TRUE"
EToString16 == ToString(m2)
EToString17 == ToString(SUBSET (1..9))

EAssert1 == Assert(TRUE, "fine")
EAssert2 == Assert(FALSE, <<"wrong", 3>>)
EAssert3 == Assert(1, 2)
EAssert4 == Assert(TRUE, 1 \div 0)
EAssert5 == Assert(1 \div 0, 2)
EAssert6 == Assert(x = 7, "x") /\ x > 1
EAssert7 == Assert(FALSE, {1, "a"})
EAssert8 == Assert(1 = 2, "expected " \o ToString(1))

EJavaTime1 == JavaTime > 1600000000
EJavaTime2 == JavaTime \in Nat

EMakeFunction1 == 1 :> 2
EMakeFunction2 == 2 :> 1
EMakeFunction3 == "a" :> 1
EMakeFunction4 == "two words" :> 1
EMakeFunction5 == (<<1, 2>> :> 3)[1, 2]
EMakeFunction6 == (1 :> 2)[2]
EMakeFunction7 == (1 :> 2) = <<2>>
EMakeFunction8 == {2, 1} :> {2, 1}
EMakeFunction9 == (1 \div 0) :> 1

ECombine1 == (1 :> 2) @@ <<5, 6>>
ECombine2 == <<5, 6>> @@ (1 :> 2)
ECombine3 == (1 :> 2) @@ 3
ECombine4 == 3 @@ (1 :> 2)
ECombine5 == ("b" :> 1) @@ ("a" :> 2)
ECombine6 == (1 :> 2) @@ ("a" :> 3)
ECombine7 == ("a" :> 3) @@ (1 :> 2)
ECombine8 == [zeta |-> 1] @@ [alpha |-> 2]
ECombine9 == <<>> @@ <<>>
ECombine10 == (3 :> "c") @@ (1 :> "a") @@ (2 :> "b")
ECombine11 == (3 :> "c") @@ (1 :> "a")
ECombine12 == [n \in Nat |-> 1] @@ <<1>>
ECombine13 == ({1} :> 1) @@ ({} :> 2)
ECombine14 == (m1 :> 1) @@ ("a" :> 2) @@ (1 :> 3)
ECombine15 == [s \in SUBSET {1} |-> 1 \div 0] @@ 5
ECombine16 == (<<1, 2, 3>> @@ <<9, 9, 9, 9>>)[4]

ESortSeq1 == SortSeq(<<3, 1, 2>>, <)
ESortSeq2 == SortSeq(<<3, 1, 2>>, LAMBDA a, b : a > b)
ESortSeq3 == SortSeq(<<>>, <)
ESortSeq4 == SortSeq(5, <)
ESortSeq5 == SortSeq(<<1, 2>>, Add)
ESortSeq6 == SortSeq(<<1, 2>>, +)
ESortSeq7 == SortSeq(<<<<2, "a">>, <<1, "b">>, <<2, "c">>, <<1, "d">>>>, LAMBDA a, b : a[1] < b[1])
ESortSeq8 == SortSeq(<<1, "a">>, <)
ESortSeq9 == SortSeq(<<1>>, +)
ESortSeq10 == Before(>, <<1, 3, 2>>)
ESortSeq11 == Before(LAMBDA a, b : a < b, [i \in {2, 1} |-> 9 - i])
ESortSeq12 == SortSeq(<<2, 2, 1, 1>>, \leq)
ESortSeq13 == SortSeq("abc", <)
ESortSeq14 == SortSeq(<<3, 1, 2>>, LAMBDA a, b : TLCSet(1, 1) /\ PrintT(<<a, b>>) /\ a < b)
ESortSeq15 == SortSeq(<<1, 2>>, LAMBDA a, b : 1 \div 0 = a)

EPermutations1 == Permutations({1, 2, 3})
EPermutations2 == Permutations({})
EPermutations3 == Permutations({m1, m2})
EPermutations4 == Permutations(Nat)
EPermutations5 == Permutations(5)
EPermutations6 == Permutations({1, "a"})
EPermutations7 == Permutations(2..3)
EPermutations8 == Permutations({2, 2})
EPermutations9 == Permutations(1..4) = {f \in [1..4 -> 1..4] : \A w \in 1..4 : \E v \in 1..4 : f[v] = w}
EPermutations11 == LET P == Permutations(1..7) IN \A f \in {7 :> 1, [i \in 1..7 |-> i], [i \in 1..7 |-> 8 - i]} : f \in P <=> DOMAIN f = 1..7
EPermutations10 == Permutations(Above)

ERandomElement1 == RandomElement(1..1000)
ERandomElement2 == RandomElement({5, 3, 9, 1})
ERandomElement3 == RandomElement([{1, 2} -> 1..100])
ERandomElement4 == RandomElement([zeta : 1..100, alpha : 1..100])
ERandomElement5 == RandomElement((1..100) \X (1..100))
ERandomElement6 == RandomElement({})
ERandomElement7 == RandomElement(1..0)
ERandomElement8 == RandomElement(Nat)
ERandomElement9 == RandomElement(5)
ERandomElement10 == [i \in 1..5 |-> RandomElement(1..10)]
ERandomElement11 == RandomElement(SUBSET (1..4))
ERandomElement12 == RandomElement([{1, 2} -> [{3, 4} -> BOOLEAN]])
ERandomElement13 == RandomElement([Nat -> {1}])
ERandomElement14 == RandomElement([{1} -> Nat])
ERandomElement15 == RandomElement([{1} -> {}])
ERandomElement16 == RandomElement([{} -> {}])
ERandomElement17 == RandomElement({n \in SUBSET {1, 2, 3} : n # {}})
ERandomElement18 == RandomElement({1, "a"})
ERandomElement19 == RandomElement([zeta : {}, alpha : {1}])
ERandomElement20 == RandomElement((-1000000000)..1000000000)
ERandomElement21 == <<Chosen, Later, Chosen>>
ERandomElement22 == RandomElement({"zz", "aa"} \cup {"mm"})
ERandomElement23 == RandomElement((-2147483647)..2147483647)

EAny1 == Any
EAny2 == 3 \in Any
EAny3 == <<Nat, "a">> \in Any
EAny4 == Any = 1
EAny5 == [f \in Any |-> 1][{1}]
EAny6 == \E a \in Any : TRUE
EAny7 == Any \subseteq Any

ETLCEval1 == TLCEval(1..3)
ETLCEval2 == TLCEval({n \in SUBSET {1, 2} : n # {}})
ETLCEval3 == TLCEval(Above)
ETLCEval4 == TLCEval([n \in SUBSET {1} |-> n])
ETLCEval5 == TLCEval([zeta |-> 1, alpha |-> 2])
ETLCEval6 == TLCEval([alpha |-> 1]).b
ETLCEval7 == TLCEval(<<1, 2>>)[3]
ETLCEval8 == TLCEval(1 \div 0)
ETLCEval9 == TLCEval(1 + "a")
ETLCEval10 == TLCEval(TLCEval(Head(<<>>)))
ETLCEval11 == TLCEval(5)
ETLCEval12 == TLCEval(Nat)
ETLCEval13 == [i \in 1..3 |-> TLCEval(RandomElement(1..1000))]
ETLCEval14 == Pass(1..2)
ETLCEval15 == Pass(Above)
ETLCEval16 == TLCEval(x..8)
ETLCEval17 == TLCEval(<<x, 1 \div 0>>)
ETLCEval18 == 1 \in {n \in SUBSET {1} : TLCEval(1 \div 0) = 1}
ETLCEval19 == {1} \in {n \in SUBSET {1} : TLCEval(1 \div 0) = 1}
ETLCEval20 == {1} \in {n \in SUBSET {1} : 1 \div 0 = 1}
ETLCEval21 == TLCEval({1, "a"})
ETLCEval22 == TLCEval([n \in Nat |-> n])
ETLCEval23 == Pass({1, "a"})
ETLCEval25 == TLCEval([zeta |-> 1, alpha |-> x])
ETLCEval26 == TLCEval(1 + {})

ETLCGet1 == TLCGet(7)
ETLCGet2 == TLCGet(1000)
ETLCGet3 == TLCGet("s:start")
ETLCGet4 == TLCGet("s:other")
ETLCGet5 == TLCGet("foo")
ETLCGet6 == TLCGet(-1)
ETLCGet7 == TLCGet({1, 2})
ETLCGet8 == TLCGet(1 \div 0)
ETLCGet9 == TLCGet("level")
ETLCGet10 == TLCSet(8, {2, 1}) /\ TLCGet(8) = {1, 2}
ETLCGet12 == {1} \in {n \in SUBSET {1} : TLCGet(1000) = 1}
ETLCGet13 == TLCGet("new" \o "register")
ETLCGet14 == TLCGet({1, "a"})
ETLCGet15 == Read(7)
ETLCGet16 == TLCSet(9, 0) /\ (\A i \in 1..5 : TLCSet(9, TLCGet(9) + i)) /\ TLCGet(9) = 15
ETLCGet18 == SelectSeq(<<69, 70, 71>>, LAMBDA n : n > TLCGet(7))

ETLCSet1 == TLCSet(1, 5)
ETLCSet2 == TLCSet("s:named", 5) /\ TLCGet("s:named") = 5
ETLCSet3 == TLCSet("foo", 1)
ETLCSet4 == TLCSet(-1, 1)
ETLCSet5 == TLCSet({1}, 1)
ETLCSet6 == TLCSet("exit", FALSE)
ETLCSet7 == TLCSet("exit", TRUE)
ETLCSet8 == TLCSet("pause", FALSE)
ETLCSet9 == TLCSet(2, 1 \div 0)
ETLCSet10 == TLCSet("s:" \o "joined", 3) /\ TLCGet("s:joined") = 3
First == "pp" \o "1"
Second == "qq" \o "2"
EStartOrder == CHOOSE s \in {Second, First} : TRUE
EMessageOnce == Assert(FALSE, {n \in SUBSET {1} : PrintT(n)})
====
