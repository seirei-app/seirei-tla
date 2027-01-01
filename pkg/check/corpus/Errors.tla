---- MODULE Errors ----
\* Each class of evaluation error in each place. A configuration gives `Bad` the error, and the error comes when
\* `x` is 2. The initial states and the other action still have states to offer after it, which shows what a
\* replay adds.
EXTENDS Integers, Sequences, FiniteSets, TLC
CONSTANT Bad(_)
VARIABLE x

Assertion(v) == Assert(v # v, <<"the value is", v>>)
Comparison(v) == v = "a"
JavaArgument(v) == Head(v) = 1
EmptySequence(v) == Head(SubSeq(<<v>>, 2, 1)) = 1
Domain(v) == [i \in 5..6 |-> i][v] = 1
Field(v) == [a |-> v].b = 1
NoCase(v) == CASE v > 2 -> TRUE
NoChoice(v) == (CHOOSE i \in {7, 8} : i = v) = 1
NotBoolean(v) == IF v THEN TRUE ELSE FALSE
NotEnumerable(v) == \E i \in Nat : i = v + 1
NotASet(v) == v \in v
Overflow(v) == v + 2147483647 > 0
Division(v) == v \div (v - 2) = 1
Register(v) == TLCGet(70 + v) = 1
Fact(v) == TLCGet("nonsense") = v
ArgumentNotANumber(v) == v + "a" = 1
NotAFunction(v) == v[1] = 1

At(v) == v = 2 => Bad(v)

Init == x = 0
Inits == x \in 0..3
InitWithError == x \in 0..3 /\ At(x)
Step == x < 4 /\ x' = x + 1
Jump == x < 4 /\ x' \in {x + 10, x + 20}
Next == Step \/ Jump
NextWithError == (x < 4 /\ x' = x + 1 /\ At(x')) \/ Jump
NextFromError == Jump \/ (At(x) /\ Step)

Invariant == At(x)
Property == [][At(x')]_x
Implied == At(x)
Constraint == At(x)
ActionConstraint == At(x')
Alias == [x |-> x, bad |-> At(x)]
Post == TLCGet("distinct") > 0 /\ Bad(2)
NotThree == x # 3
NotThreeStep == [][x' # 3]_x
Cut == x # 2
CutStep == x' # 2
====
