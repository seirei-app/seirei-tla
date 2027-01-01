---- MODULE RootUsesExpanded ----
\* RootUses without INSTANCE. Each use has a variable of its own: a for the outermost use, b and c for the uses
\* that come inside of it. Of a fairness condition, this is the ENABLED in its meaning.
EXTENDS Naturals, TLC
VARIABLES x, a, b, c
DirectYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
DirectNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
EnabledYes == ENABLED ((x' = 2 /\ (ENABLED ((x = 2 /\ ENABLED (c' = 3)) /\ x' = 5))') /\ a' = 1)
EnabledNo == ENABLED ((x' = 2 /\ (ENABLED ((x = 1 /\ ENABLED (c' = 3)) /\ x' = 5))') /\ a' = 1)
OperatorYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
OperatorNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
KeepYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
KeepNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
CallYes == ENABLED (x' = 2 /\ b' = 1) /\ ENABLED (a' = 3)
CallNo == ENABLED ((x' = 1 /\ x' = 2) /\ b' = 1) /\ ENABLED (a' = 3)
LambdaYes == ENABLED (x' = 2 /\ b' = 1) /\ ENABLED (a' = 3)
LambdaNo == ENABLED ((x' = 1 /\ x' = 2) /\ b' = 1) /\ ENABLED (a' = 3)
KeepLambdaYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
KeepLambdaNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
PassedYes == ENABLED (x' = 2 /\ b' = 1) /\ ENABLED (a' = 3)
PassedNo == ENABLED ((x' = 1 /\ x' = 2) /\ b' = 1) /\ ENABLED (a' = 3)
LocalYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
LocalNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
TwoInstancesYes == ENABLED ((x' = 2 /\ (ENABLED ((x = 2 /\ ENABLED (c' = 3)) /\ b' = 1))') /\ a' = 1)
TwoInstancesNo == ENABLED ((x' = 2 /\ (ENABLED ((x = 1 /\ ENABLED (c' = 3)) /\ b' = 1))') /\ a' = 1)
ChainYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
ChainNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
InLetYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
InLetNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
ThroughYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
ThroughNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
NamedYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
NamedNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)

RecursionYes ==
  ENABLED (x' = 2 /\ ENABLED ((x' = 2 /\ ENABLED ((x' = 2 /\ ENABLED (TRUE /\ c' = 1)) /\ b' = 1)) /\ a' = 1))
RecursionNo ==
  ENABLED (x' = 1 /\ ENABLED ((x' = 2 /\ x' = 1
    /\ ENABLED ((x' = 2 /\ x' = 1 /\ ENABLED (TRUE /\ c' = 1)) /\ b' = 1)) /\ a' = 1))
TwiceYes == ENABLED (x' = 2 /\ ENABLED ((x' = 2 /\ ENABLED (TRUE /\ b' = 1)) /\ a' = 1))
TwiceNo == ENABLED (x' = 1 /\ ENABLED (((x' = 1 /\ ENABLED ((TRUE /\ x' = 2) /\ b' = 1)) /\ x' = 2) /\ a' = 1))
BesideYes == ENABLED (((x' = 2 /\ ENABLED (c' = 3)) /\ ENABLED (b' = 1)) /\ a' = 1)
BesideNo == ENABLED ((((x' = 1 /\ ENABLED (c' = 3)) /\ ENABLED (b' = 1)) /\ x' = 2) /\ a' = 1)
DownYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
DownNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
RoundYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
RoundNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
BackYes == ENABLED ((a' = 1 /\ (x' = 2 /\ ENABLED (c' = 3))) /\ a' = 1)
BackNo == ENABLED ((a' = 1 /\ (x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
OwnYes == ENABLED ((b' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
OwnNo == ENABLED ((b' = 2 /\ (b' = 1 /\ ENABLED (c' = 3))) /\ a' = 1)
NestedYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
NestedNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
AcrossYes == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)
AcrossNo == ENABLED (((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1)
ParametersYes == ENABLED ((x' = 0 /\ (x' + 2 = 2 /\ ENABLED (c' = 3))) /\ a' = 1)
ParametersNo == ENABLED ((x' = 0 /\ (x' + 2 = 1 /\ ENABLED (c' = 3))) /\ a' = 1)
FirstYes == ENABLED (((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1) \cdot (a = 1))
FirstNo == ENABLED ((((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1) \cdot (a = 1))
SecondYes == ENABLED ((x' = 2 /\ a' = 1) \cdot ((x = 2 /\ ENABLED (c' = 3)) /\ a = 1))
SecondNo == ENABLED ((x' = 2 /\ a' = 1) \cdot ((x = 1 /\ ENABLED (c' = 3)) /\ a = 1))
ComposedYes == ENABLED (((b' = 3) \cdot (b = 3 /\ x' = 2)) /\ a' = 1)
ComposedNo == ENABLED ((x' = 2 /\ ((b' = 3) \cdot (b = 3 /\ x' = 1))) /\ a' = 1)

FairYes == ENABLED (((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1) /\ a' # x)
FairNo == ENABLED ((((x' = 1 /\ ENABLED (c' = 3)) /\ x' = 2) /\ a' = 1) /\ a' # x)
Claimed == ENABLED ((x' = 2 /\ ENABLED (c' = 3)) /\ a' = 1)

Init == x \in 0..2 /\ a = 0 /\ b = 0 /\ c = 0
Next == UNCHANGED <<x, a, b, c>>
Inv == PrintT(ToString(<<"Uses", x,
  DirectYes, DirectNo, EnabledYes, EnabledNo, OperatorYes, OperatorNo, KeepYes, KeepNo, CallYes, CallNo, LambdaYes,
  LambdaNo, KeepLambdaYes, KeepLambdaNo, PassedYes, PassedNo, LocalYes, LocalNo, TwoInstancesYes, TwoInstancesNo,
  ChainYes, ChainNo, InLetYes, InLetNo, ThroughYes, ThroughNo, NamedYes, NamedNo, RecursionYes, RecursionNo,
  TwiceYes, TwiceNo, BesideYes, BesideNo, DownYes, DownNo, RoundYes, RoundNo, BackYes, BackNo, OwnYes, OwnNo,
  NestedYes, NestedNo, AcrossYes, AcrossNo, ParametersYes, ParametersNo, FirstYes, FirstNo, SecondYes, SecondNo,
  ComposedYes, ComposedNo, FairYes, FairNo, Claimed>>))
====
