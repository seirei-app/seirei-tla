---- MODULE Probability ----
EXTENDS Integers, TLC, Randomization
VARIABLE x

(* The values come first. TLC stops at the first error, so those are in the configurations. *)
ASSUME PrintT(<<
    RandomSubsetSet(5, "0.1", 1..30),
    RandomSubsetSet(5, "1", 1..3),
    RandomSubsetSet(5, "0", 1..3),
    RandomSubsetSet(5, "1e-1", 1..30),
    RandomSubsetSet(5, " .5 ", 1..4),
    RandomSubsetSet(5, "5.E-1d", 1..4),
    RandomSubsetSet(5, "+0.5f", 1..4),
    RandomSubsetSet(5, "NaN", 1..4),
    RandomSubsetSet(5, "-0", 1..4),
    RandomSubsetSet(4, "0.5", {1, 2}),
    RandomSubsetSet(1, "0.5", {})
>>)

Init == x = 0
Next == UNCHANGED x
Wrong0 == PrintT(RandomSubsetSet(5, "1.1", 1..4))
Wrong1 == PrintT(RandomSubsetSet(5, "-0.1", 1..4))
Wrong2 == PrintT(RandomSubsetSet(5, "half", 1..4))
Wrong3 == PrintT(RandomSubsetSet(5, "", 1..4))
Wrong4 == PrintT(RandomSubsetSet(5, "1e", 1..4))
Wrong5 == PrintT(RandomSubsetSet(5, "Infinity", 1..4))
Wrong6 == PrintT(RandomSubsetSet(5, 1, 1..4))
Wrong7 == PrintT(RandomSubsetSet("a", "0.1", 1..4))
Wrong8 == PrintT(RandomSubsetSet(-1, "0.1", 1..4))
Wrong9 == PrintT(RandomSubsetSet(5, "0.1", 4))
Wrong10 == PrintT(RandomSubsetSet(5, "0.1", {1, 2}))
Wrong11 == PrintT(RandomSubsetSet(3, "0.5", Int))
====
