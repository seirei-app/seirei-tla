---- MODULE SequenceOperators ----
(* The operators of Sequences, which TLC has in Java. *)
EXTENDS Integers, Sequences
Inc(x) == x + 1
IsBig(x) == x > 1
Select(s, Test(_)) == SelectSeq(s, Test)
Lazy == [x \in {1, 2} |-> x * 10]
Unsorted == [i \in {2, 1} |-> i]

ESeq1 == Seq({1, 2})
ESeq2 == <<1, 2, 1>> \in Seq({1, 2})
ESeq3 == <<1, 3>> \in Seq({1, 2})
ESeq4 == <<>> \in Seq({})
ESeq5 == 5 \in Seq({1})
ESeq6 == "ab" \in Seq({1})
ESeq7 == \E s \in Seq({1}) : TRUE
ESeq8 == <<1, "a">> \in Seq(Nat)
ESeq9 == Seq({1}) = Seq({1})
ESeq10 == [i \in 1..2 |-> i] \in Seq(Nat)
ESeq11 == Seq(Nat) = {}

ELen1 == Len(<<>>)
ELen2 == Len(<<1, 2, 3>>)
ELen3 == Len("abc")
ELen4 == Len("")
ELen5 == Len([i \in 1..4 |-> i])
ELen6 == Len([i \in {3, 1, 2} |-> i])
ELen7 == Len([i \in 2..4 |-> i])
ELen8 == Len(5)
ELen9 == Len({1, 2})
ELen10 == Len([a |-> 1])
ELen11 == Len([i \in Nat |-> i])
ELen12 == Len([i \in 1..3 |-> 1 \div 0])
ELen13 == Len([i \in SUBSET {} |-> i])
ELen14 == Len("quote \" and \\ and tab \t")
ELen15 == Len([i \in 1..0 |-> i])
ELen16 == Len({1, "a"})
ELenUnits == Len("é😀")
ELen17 == Len([i \in {1, 2}, j \in {1} |-> i])
ELen18 == Len([x \in Seq({1}) |-> 1])

EConcat1 == <<1, 2>> \o <<3>>
EConcat2 == <<>> \o <<1>>
EConcat3 == <<1>> \o <<>>
EConcat4 == "ab" \o "cd"
EConcat5 == "" \o ""
EConcat6 == "ab" \o <<1>>
EConcat7 == <<1>> \o "ab"
EConcat8 == 5 \o <<1>>
EConcat9 == <<1>> \o {1}
EConcat10 == ("ab" \o "cd") = "abcd"
EConcat11 == ("new" \o "text") \in STRING
EConcat12 == Lazy \o Unsorted
EConcat13 == {"zz" \o "1", "aa" \o "1", "zz"}
EConcat14 == [x \in {"con" \o "cat"} |-> 1]
EConcat15 == <<1>> \circ <<2>>
EConcat16 == [concat |-> 1]["con" \o "cat"]
EConcat17 == "a" < ("b" \o "c")
EConcat18 == <<1, 2>> \o [i \in 2..3 |-> i]

EAppend1 == Append(<<1>>, 2)
EAppend2 == Append(<<>>, {2, 1, 1})
EAppend3 == Append("ab", "c")
EAppend4 == Append(5, 1)
EAppend5 == Append([i \in 1..2 |-> i], "x")
EAppend6 == Append({}, 1)
EAppend7 == Append([b |-> 1, a |-> 2], 1)

EHead1 == Head(<<3, 1>>)
EHead2 == Head(<<>>)
EHead3 == Head("abc")
EHead4 == Head(Lazy)
EHead5 == Head(Nat)
EHead6 == Head([b |-> 1, a |-> 2])

ETail1 == Tail(<<3, 1>>)
ETail2 == Tail(<<1>>)
ETail3 == Tail(<<>>)
ETail4 == Tail("abc")
ETail5 == Tail("")
ETail6 == Tail({1})
ETail7 == Tail(Unsorted)
ETailUnits == Tail("éa")
ETail8 == Tail(Tail("xab")) = "b"

ESubSeq1 == SubSeq(<<1, 2, 3>>, 2, 3)
ESubSeq2 == SubSeq(<<1, 2, 3>>, 3, 2)
ESubSeq3 == SubSeq(<<1, 2, 3>>, 0, 2)
ESubSeq4 == SubSeq(<<1, 2, 3>>, 2, 4)
ESubSeq5 == SubSeq(<<1, 2, 3>>, 4, 4)
ESubSeq6 == SubSeq("abc", 2, 3)
ESubSeq7 == SubSeq("abc", 2, 9)
ESubSeq8 == SubSeq("abc", 0, 1)
ESubSeq9 == SubSeq("abc", 5, 4)
ESubSeqUnits == <<SubSeq("a😀b", 2, 3), SubSeq("a😀b", 4, 4)>>
ESubSeq10 == SubSeq(<<1, 2>>, "a", 2)
ESubSeq11 == SubSeq(<<1, 2>>, 1, "a")
ESubSeq12 == SubSeq(5, 1, 2)
ESubSeq13 == SubSeq(5, "a", 2)
ESubSeq14 == SubSeq(<<>>, 1, 0)
ESubSeq15 == SubSeq(<<1, 2>>, -5, -7)
ESubSeq16 == SubSeq(<<1, 2>>, -7, -5)
ESubSeq17 == SubSeq(Lazy, 1, 1)

ESelectSeq1 == SelectSeq(<<1, 2, 3>>, IsBig)
ESelectSeq2 == SelectSeq(<<3, 1, 2>>, LAMBDA x : x < 3)
ESelectSeq3 == SelectSeq(<<>>, IsBig)
ESelectSeq4 == SelectSeq(<<1>>, Inc)
ESelectSeq5 == SelectSeq(<<1>>, LAMBDA x : x + 1)
ESelectSeq6 == SelectSeq(5, IsBig)
ESelectSeq7 == SelectSeq("abc", IsBig)
ESelectSeq8 == SelectSeq(<<2, "a">>, IsBig)
ESelectSeq9 == SelectSeq(<<2, 1>>, LAMBDA x : 1 \div (x - 1) = 1)
ESelectSeq10 == Select(<<1, 2>>, IsBig)
ESelectSeq11 == Select(<<1, 2>>, LAMBDA y : ~IsBig(y))
ESelectSeq12 == Select(<<1>>, Inc)
ESelectSeq13 == SelectSeq(<<1, 2>>, LAMBDA x : "a" = x)
ESelectSeq14 == SelectSeq(<<<<1, 2>>, <<2>>, <<>>>>, LAMBDA s : SelectSeq(s, IsBig) # <<>>)
ESelectSeq15 == LET n == 2 Same(x) == x = n IN SelectSeq(<<1, 2, 2>>, Same)
ESelectSeq16 == SelectSeq(Lazy, LAMBDA x : x > 10)
ESelectSeq17 == SelectSeq(<<[b |-> 1, a |-> 2], [a |-> 1]>>, LAMBDA r : r.a = 2)
ESelectSeq18 == SelectSeq(<<"a">>, LAMBDA x : x + 1 = 2)
ESelectSeq19 == SelectSeq(<<1, 2, 3, 4>>, LAMBDA x : \E y \in 1..2 : x = 2 * y)
ESelectSeq20 == SelectSeq([i \in 2..3 |-> i], IsBig)
====
