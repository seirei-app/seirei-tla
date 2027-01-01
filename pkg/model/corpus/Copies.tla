------------------------------- MODULE Copies -------------------------------
(* Which copies of a definition see a replacement. EXTENDS shares the definition, INSTANCE copies it. *)
EXTENDS CopiesShared, FiniteSets

VARIABLE x

Double(a) == 2 * a
Triple(a) == 3 * a
Plain == INSTANCE CopiesShared
Given == INSTANCE CopiesParameter WITH K <- 7, Op <- Double
Asked(k) == INSTANCE CopiesParameter WITH K <- k, Op <- Triple
LOCAL INSTANCE CopiesLocal
Deep == INSTANCE CopiesDeep WITH D <- 30

Other == 100
OtherOp(a) == <<"other", a>>
Later == 200 + 0
OtherPair(a, b) == <<a, b>>

Spec == x = 0 /\ [][x' = x]_x
Show == \A shown \in {<<1, Value>>, <<2, UsesValue>>, <<3, Applied(1)>>,
                      <<4, Plain!Value>>, <<5, Plain!UsesValue>>, <<6, Plain!Applied(1)>>,
                      <<7, Given!Kept>>, <<8, Given!Used>>, <<9, Given!Value>>, <<10, Given!Apply>>,
                      <<11, Deep!Below!Kept>>, <<12, Deep!Below!Apply>>, <<13, Deep!Value>>,
                      <<14, LocalValue>>, <<15, Double(1)>>, <<16, Later>>} : [](x # shown)
(* Only an operator of FiniteSets can show a replacement of a native operator and of its copies. *)
ShowCount == \A counted \in {<<1, Cardinality({1, 2})>>, <<2, Plain!Count>>, <<3, Count>>} : [](x # counted)
AskedInState == x # Asked(x)!Value
(* These have one parameter more than the definition that they copy. *)
ShowAsked == \A asked \in {<<1, Asked(8)!Kept>>, <<2, Asked(8)!Used>>, <<3, Asked(8)!Value>>,
                           <<4, Asked(8)!Apply>>} : [](x # asked)
=============================================================================
