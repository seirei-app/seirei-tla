---- MODULE Symmetry ----
\* States that differ only in the names of model values, and symmetry sets that are written in many ways.
EXTENDS Integers, FiniteSets, Sequences, TLC
CONSTANTS a, b, c, A, B, Single, Replaced
VARIABLES x, y

P == {a, b, c}
OnlyA == {a}
Init == x = {} /\ y = 0
Add(p) == p \notin x /\ x' = x \cup {p} /\ y' = y
Count == y' = (y + 1) % 3 /\ x' = x
Next == Count \/ \E p \in P : Add(p)
NextEnds == y < 2 /\ ((y' = y + 1 /\ x' = x) \/ \E p \in P : Add(p))
NextPrints == Next /\ PrintT(<<x, x', y'>>)
NextUnfair == Count \/ Add(a) \/ (a \in x /\ Add(b)) \/ (b \in x /\ Add(c))
InitMany == x \in SUBSET P /\ y \in 0..1
InitPairs == x \in {{p, q} : p \in P, q \in {b, c}} /\ y = 0

\* Groups.
Full == Permutations(P)
Generators == {f \in Permutations(P) : f[a] = b}
Turn == (a :> b @@ b :> c @@ c :> a)
Turns == CHOOSE s \in {{Turn, [p \in P |-> Turn[Turn[p]]]}} : TRUE
TwoSets == Permutations({a}) \cup Permutations({b, c})
Overlapping == Permutations({a, b}) \cup Permutations({b, c})
Named == Full
Choice == IF Cardinality(P) = 3 THEN Permutations(P) ELSE {}
Of(S) == Permutations(S)
Called == Of(P)
NamedSets == Permutations(A) \cup Permutations(B)

\* Sets that TLC takes for sets with less than two elements.
SmallOne == Permutations({a})
SmallNamed == Permutations(Single)
SmallReplaced == Permutations(OnlyA)
SmallBoth == Permutations(Single) \cup Permutations(OnlyA)
SmallSwap == {[p \in {a, b} |-> IF p = a THEN b ELSE a]}
SmallSwaps == {[p \in {a, b} |-> IF p = a THEN b ELSE a],
  \* This one too.
  [p \in {b, c} |-> IF p = b THEN c ELSE b]}
SmallChoice == IF a # b THEN Permutations({a, b}) ELSE {}
SmallCase == CASE a = b -> {} [] OTHER -> Permutations({a, b})
SmallFilter == {f \in Permutations(P) : f = Turn}
SmallIndex == [n \in {1} |-> Permutations({a, b})][1]
SmallField == [f |-> Permutations({a, b})].f
SmallReplacement == Permutations(Replaced) \cup Permutations({b, c})

\* What is checked.
Two == Cardinality(x) < 2 \/ y # 1
Early == Cardinality(x) < 3
NotB == b \notin x
Grows == [][Cardinality(x') < 3]_<<x, y>>
Starts == Cardinality(x) # 2
Bound == Cardinality(x) < 3
NoA == a \notin x
Slow == y' # 2 \/ x = {}
Level == TLCGet("level") < 4
Alias == [x |-> x, size |-> Cardinality(x), next |-> x', level |-> TLCGet("level")]
Post == PrintT(<<TLCGet("distinct"), TLCGet("generated"), TLCGet("diameter")>>)
====
