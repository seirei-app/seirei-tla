----------------------------- MODULE Refinement -----------------------------
(* PROPERTY and SPECIFICATION through INSTANCE, with and without parameters. *)
EXTENDS Naturals
CONSTANT Sizes
VARIABLES x, y
vars == <<x, y>>
Init == x = 0 /\ y = 0
Next == x' = (x + 1) % 3 /\ y' = y
Own == Init /\ [][Next]_vars
Target == INSTANCE RefinementTarget WITH value <- x, Limit <- 3
Mapped == INSTANCE RefinementTarget WITH value <- x + y, Limit <- 3
Asked(n) == INSTANCE RefinementTarget WITH value <- x, Limit <- n
AskedTwo(n, v) == INSTANCE RefinementTarget WITH value <- v, Limit <- n
Middle == INSTANCE RefinementMiddle WITH count <- x, Size <- 3
MiddleAsked(s) == INSTANCE RefinementMiddle WITH count <- x, Size <- s
value == x
Limit == 3
Implicit == INSTANCE RefinementTarget

Renamed == Target!Spec
RenamedFair == Target!FairSpec
Conjunction == Target!Spec /\ Target!Live
AskedSpec == Asked(3)!Spec
AskedFair == Asked(1 + 2)!FairSpec
AskedBelow == Asked(3)!Below(4)
AskedBegin == Asked(3)!Begin
TwoSpec == AskedTwo(3, x + y)!Spec
AllSizes == \A n \in Sizes : Asked(n)!Spec
AllSizesFair == \A n \in Sizes : Asked(n)!FairSpec
AllSums == \A n \in Sizes : Asked(n + 1)!Always
AllTwo == \A n \in Sizes, m \in 1..2 : AskedTwo(n, x + m)!Always
MiddleSpec == Middle!Spec
MiddleAskedSpec == MiddleAsked(3)!Spec
MiddleAskedAsked == MiddleAsked(3)!Asked
MiddleAskedAll == MiddleAsked(4)!AskedAll
MiddleInner == Middle!Inner!Spec
Identity(a) == a
IdentityOfCopy == Identity(Target!Spec)
ImplicationOfCopy == Target!Spec => Target!Always
ImplicationInCopy == Target!Implication
ConstantOfCopy == Target!LimitOnly /\ Target!Spec
CopyWithArguments == Target!WithArguments
AskedWithArguments == Asked(3)!WithArguments
CopyBelow == Target!Below(4)
CopyBelowLimit == Target!BelowLimit
CopyAll == Target!AllBelow
CopyTheorem == Target!Correct
ImplicitSpec == Implicit!Spec
MappedSpec == Mapped!Spec
CopyBounded == Target!Bounded
AskedBounded == Asked(3)!Bounded
y_of == y
OtherNext == x' = x /\ y' = y
=============================================================================
