---- MODULE RootUses ----
\* Uses of an instance inside of each other. What comes from outside of a use reads x', and not the u' of that use.
\* RootUsesExpanded has the same definitions without INSTANCE. In each Yes, x' and u' have different values, so it
\* is false if they are one variable. Each No is true if its first conjunct reads the u' of the other use.
EXTENDS Naturals, TLC
VARIABLE x
I == INSTANCE Uses WITH u <- x
K == INSTANCE Uses WITH u <- x
O == INSTANCE UsesOuter WITH y <- x
N(z) == INSTANCE UsesOuter WITH y <- z
P(w) == INSTANCE Uses WITH u <- x + w
Mine(q) == I!Given(q)
Passed(F(_)) == I!Call(F)
PassedOne(F(_)) == I!CallOne(F)
GivenTwo(a) == I!Given(a /\ x' = 2)
Twice(F(_), p) == F(F(p))
RECURSIVE R(_)
R(n) == IF n = 0 THEN TRUE ELSE I!Mix(R(n - 1))
RECURSIVE S(_)
S(n) == IF n = 0 THEN TRUE ELSE I!MixOne(IF n = 1 THEN TRUE ELSE x' = 2 /\ S(n - 1))

DirectYes == I!Given(I!Two)
DirectNo == I!Given(I!One /\ x' = 2)
EnabledYes == I!Given(x' = 2 /\ (ENABLED (I!HasTwo /\ x' = 5))')
EnabledNo == I!Given(x' = 2 /\ (ENABLED (I!HasOne /\ x' = 5))')
OperatorYes == Mine(I!Two)
OperatorNo == Mine(I!One /\ x' = 2)
KeepYes == I!Keep(I!Given, I!Two)
KeepNo == I!Keep(I!Given, I!One /\ x' = 2)
CallYes == I!Call(I!Given)
CallNo == I!CallOne(GivenTwo)
LambdaYes == I!Call(LAMBDA a : I!Given(a))
LambdaNo == I!CallOne(LAMBDA a : I!Given(a /\ x' = 2))
KeepLambdaYes == I!Keep(LAMBDA a : I!Given(a), I!Two)
KeepLambdaNo == I!Keep(LAMBDA a : I!Given(a), I!One /\ x' = 2)
PassedYes == Passed(I!Given)
PassedNo == PassedOne(GivenTwo)
LocalYes == LET D(y) == I!Given(y) IN I!Keep(D, I!Two)
LocalNo == LET D(y) == I!Given(y /\ x' = 2) IN I!Keep(D, I!One)
TwoInstancesYes == K!Given(x' = 2 /\ (I!Given(K!HasTwo))')
TwoInstancesNo == K!Given(x' = 2 /\ (I!Given(K!HasOne))')
ChainYes == O!J!Given(O!J!Two)
ChainNo == O!J!Given(O!J!One /\ x' = 2)
InLetYes == I!InLet(I!Two)
InLetNo == I!InLet(I!One /\ x' = 2)
ThroughYes == I!Through(I!Two)
ThroughNo == I!Through(I!One /\ x' = 2)
NamedYes == I!Named(I!Two)
NamedNo == I!Named(I!One /\ x' = 2)

RecursionYes == ENABLED R(3)
RecursionNo == ENABLED S(3)
TwiceYes == ENABLED Twice(I!Mix, TRUE)
TwiceNo == ENABLED Twice(LAMBDA p : I!MixOne(p /\ x' = 2), TRUE)
BesideYes == I!Given(I!Beside(I!Two))
BesideNo == I!Given(I!Beside(I!One) /\ x' = 2)
DownYes == I!Down(I!Two, 2)
DownNo == I!Down(I!One /\ x' = 2, 2)
RoundYes == I!Round(LAMBDA a : a, I!Two)
RoundNo == I!Round(LAMBDA a : a /\ x' = 2, I!One)
BackYes == I!Back(LAMBDA a : a /\ I!Two)
BackNo == I!Back(LAMBDA a : a /\ I!One /\ x' = 2)
OwnYes == N(x)!Own
OwnNo == N(x)!OwnOne
NestedYes == N(x)!J!Given(N(x)!J!Two)
NestedNo == N(x)!J!Given(N(x)!J!One /\ x' = 2)
AcrossYes == N(x)!Give(N(x)!J!Two)
AcrossNo == N(x)!Give(N(x)!J!One /\ x' = 2)
ParametersYes == P(1)!Given(x' = 0 /\ P(2)!Two)
ParametersNo == P(1)!Given(x' = 0 /\ P(2)!One)
FirstYes == I!First(I!Two)
FirstNo == I!First(I!One /\ x' = 2)
SecondYes == I!Second(x' = 2, I!HasTwo)
SecondNo == I!Second(x' = 2, I!HasOne)
ComposedYes == I!Given(I!Composed)
ComposedNo == I!Given(x' = 2 /\ I!ComposedOne)

FairYes == I!Fair(I!Two)
FairNo == I!Fair(I!One /\ x' = 2)
THEOREM Claimed == I!Given(I!Two)

Init == x \in 0..2
Next == UNCHANGED x
Inv == PrintT(ToString(<<"Uses", x,
  DirectYes, DirectNo, EnabledYes, EnabledNo, OperatorYes, OperatorNo, KeepYes, KeepNo, CallYes, CallNo, LambdaYes,
  LambdaNo, KeepLambdaYes, KeepLambdaNo, PassedYes, PassedNo, LocalYes, LocalNo, TwoInstancesYes, TwoInstancesNo,
  ChainYes, ChainNo, InLetYes, InLetNo, ThroughYes, ThroughNo, NamedYes, NamedNo, RecursionYes, RecursionNo,
  TwiceYes, TwiceNo, BesideYes, BesideNo, DownYes, DownNo, RoundYes, RoundNo, BackYes, BackNo, OwnYes, OwnNo,
  NestedYes, NestedNo, AcrossYes, AcrossNo, ParametersYes, ParametersNo, FirstYes, FirstNo, SecondYes, SecondNo,
  ComposedYes, ComposedNo, Claimed>>))
====
