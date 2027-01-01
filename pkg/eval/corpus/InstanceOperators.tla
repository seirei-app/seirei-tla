---- MODULE InstanceOperators ----
(* Operators that TLC has in Java, reached through an INSTANCE, and what it evaluates once. *)
EXTENDS Integers
S == INSTANCE Sequences
T == INSTANCE TLC
I == INSTANCE InstanceOperatorsTarget WITH c <- 2
Times(c) == INSTANCE InstanceOperatorsTarget
B == INSTANCE Bags

ELen == S!Len(<<1, 2>>)
ELenFails == S!Len(5)
EConcat == S!\o(<<1>>, <<2>>)
ESelectSeq == S!SelectSeq(<<1, 2>>, LAMBDA x : x > 1)
ESelectNamed == S!SelectSeq(<<1, 2>>, I!Inc)
EAny == T!Any
EEmptyBag == B!EmptyBag
EMakeFunction == T!:>(1, 2)
EEvaluated == I!Evaluated
EEvaluatedFails == I!Fails
ESelected == I!Selected
ETimes == Times(3)!Selected
ETimesOnce == Times(3)!Evaluated
ELet == LET L == INSTANCE Sequences IN L!Tail(<<1, 2>>)
====
