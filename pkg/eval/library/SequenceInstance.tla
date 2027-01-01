--------------------------- MODULE SequenceInstance ---------------------------
(* The operators of the library through an INSTANCE, and as arguments. *)
EXTENDS Integers, Sequences, TLC

S == INSTANCE SequencesExt
F == INSTANCE FiniteSetsExt
LOCAL INSTANCE BagsExt
U == INSTANCE Functions
T == INSTANCE SequenceTarget WITH base <- 7

Two(Op(_, _), a, b) == Op(a, b)
Two2(Op(_, _), a, b) == Two(Op, a, b)
One(Op(_), a) == Op(a)
Pair(x, y) == <<x, y>>

EInstance1 == S!IsPrefix(<<1>>, <<1, 2>>)
EInstance2 == S!FoldLeft(Pair, 0, <<1, 2>>)
EInstance3 == S!ReplaceAllSubSeqs("x", "", "abc")
EInstance4 == S!ReplaceFirstSubSeq("x", "b", "abcb")
EInstance5 == S!SetToSeq({2, 1})
EInstance6 == F!FoldSet(Pair, 0, {3, 1, 2})
EInstance7 == F!kSubset(2, 1..3)
EInstance8 == FoldBag(Pair, 0, 1 :> 2)
EInstance9 == U!AntiFunction([a |-> 1, b |-> 0, c |-> 1])
EInstance10 == U!FoldFunction(Pair, 0, <<4, 5>>)
EInstance11 == S!SelectInSeq(<<1, 2>>, LAMBDA x : x = 2)
EInstance12 == F!Quantify({1, 2, 3}, LAMBDA x : x > 1)
EInstance13 == S!SetToSortSeq({1, 2}, >)
EInstance14 == S!IsPrefix(1, 2)
EInstance15 == T!Folded(<<1, 2>>)
EInstance16 == T!Prefixed(<<1, 2>>)
EInstance17 == T!Replaced("abab")
EInstance18 == T!Subsets(2)
EInstance19 == T!FoldLeft(Pair, 0, <<1>>)
EInstance20 == S!ReplaceAllSubSeqs(<<9>>, <<2>>, <<1, 2>>)

EArgument1 == Two(S!IsPrefix, <<1>>, <<1, 2>>)
EArgument2 == Two2(S!RemoveFirst, <<1, 2, 1>>, 1)
EArgument3 == S!FoldLeft(S!RemoveFirst, <<1, 2, 1, 3>>, <<1, 1, 2>>)
EArgument4 == F!FoldSet(F!kSubset, {1, 2, 3}, {2})
EArgument5 == One(S!SetToSeq, {2, 1})
EArgument6 == One(S!Suffixes, <<2, 1>>)
EArgument7 == One(U!AntiFunction, <<5, 5>>)
EArgument8 == One(U!IsInjective, <<5, 5>>)
EArgument9 == S!SelectInSeq(<<<<1, 1>>, <<1, 2>>>>, U!IsInjective)
EArgument10 == SelectSeq(<<<<1, 1>>, <<1, 2>>>>, U!IsInjective)
EArgument11 == S!SetToSortSeq({<<1, 1>>, <<1>>, <<>>}, S!IsPrefix)
EArgument12 == S!FoldLeft(S!Contains, <<5>>, <<5>>)
EArgument13 == S!FoldLeft(S!Contains, 5, <<5>>)
EArgument14 == S!FoldLeft(S!Cons, <<>>, <<<<1>>, <<2>>>>)
EArgument15 == One(S!LongestCommonPrefix, {"cc", "cd"})
EArgument16 == One(S!AllSubSeqs, <<2, 1>>)
EArgument17 == One(S!SetToSeqs, {1, 2})
EArgument18 == Two(F!kSubset, 1, {1, 2})
=============================================================================
