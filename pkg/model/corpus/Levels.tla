------------------------------- MODULE Levels -------------------------------
(* Which modules see another meaning of Nat. LevelsLow extends Naturals, LevelsMiddle extends LevelsLow, and this
   module extends LevelsMiddle. LevelsApart extends Naturals too, but it is only instantiated. *)
EXTENDS LevelsMiddle, Integers

VARIABLE x

Apart == INSTANCE LevelsApart
ApartWith == INSTANCE LevelsApartWith WITH K <- 2
Numbers == INSTANCE Naturals

MyNat == {0, 1, 2, 3}
MyOther == {0, 1}
MyLess(a, b) == TRUE

RootNat == Nat
RootPick == {n \in {0, 1, 2, 3, 4} : n \in Nat}
Spec == x = 0 /\ [][x' = x]_x
Show == \A shown \in {<<1, LowNat>>, <<2, LowPick>>, <<3, MiddleNat>>, <<4, MiddlePick>>, <<5, RootNat>>,
                      <<6, RootPick>>, <<7, Apart!ApartNat>>, <<8, Apart!ApartPick>>, <<9, ApartWith!ApartNat>>,
                      <<10, Numbers!Nat>>, <<11, Four>>, <<12, 2 < 1>>, <<13, LowLess>>, <<14, Apart!ApartLess>>}
           : [](x # shown)
Typed == x \in Nat
Small == x \in MyNat

ASSUME Root == 1 \in Nat
=============================================================================
