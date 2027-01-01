# Library corpus

What TLC 1.8.0 answers for the operators of the modules beyond the standard ones. The format is that of the [evaluator corpus](../corpus/README.md). `oracle/record_library.sh` writes the `.answers` and `.names` files here.

## Graphs, numbers and drawings

The cases leave these differences out. `graph_differences_tests.blood` checks what happens here.

| Case | TLC | Here |
|---|---|---|
| `CausalOrder` of a log with concurrent events | It visits the nodes in the order of a Java hash table of fingerprints. Each run picks the polynomial of these at random unless `-fp` names one, so the order can differ from run to run. | It visits them in the order in which the log names them first. This is a causal order too. |
| `CausalOrder` of a log whose events depend on each other in a circle | A shorter log without these events | An error |
| `choose(n, k)` for a large `n`, such as `choose(65536, 2)` | The index into a table wraps around. That is an index out of bounds, or the number of another place. | The number, or an overflow error |
| `PointOnLine` where the distance of the ends does not fit into 32 bits | The distance wraps around | An overflow error |
| `ChiSquare` with a hexadecimal number as the level, such as `"0x1p-3"` | It reads the number | An error that shows the text |
| `ChiSquare` with a level of 10^15 or more | The message groups the digits | The message shows the number without groups |
| `NodesOfDirectedMultiGraph` | It uses the layout algorithms of a Java library | Refused |
| `DotDiGraph(G, LAMBDA v : "a", LAMBDA e : "b")`, where the text of an operator is only a number or a string | It says that this is no operator | An answer |

TLC replaces `factorial` of `Combinatorics` with Java code, but never uses that, because `factorial` is a function and no operator. So it is evaluated from its text here too.

`TransitiveClosure.tla` is there because TLC replaces `Warshall` in any module with that name. No library has one.

## Sequences, sets and functions

These cases are not recorded, because TLC crashes or has a limit that it does not report. `collections_tests.blood` holds the answers here.

| Case | TLC | Here |
|---|---|---|
| `LongestCommonPrefix({"q_long", "q_"})`, where the first string in TLC's order is longer than another one | An index out of bounds | The prefix, as the text of the definition says |
| `FoldLeft(\cup, {}, s)`, `SelectInSeq(s, ~)`: an operator of the language as the operator to apply | A null pointer | An answer |
| `Quantify(S, LAMBDA x : "a")`, where the text of the operator is only a number or a string | A message about a Java class cast | The message for an operator that gives no boolean |
| `SelectInSeq(s, Len)`, where the operator gives no boolean and is one that TLC has in Java | The message shows the Java method | The message shows `<Operator Len>` |
| `FoldSet(Op, b, 5)`, `IsPrefix(1, <<1>>)`, `SetToSeq(5)` | A message about a Java class cast or a null pointer | `Unchecked`, with the operator, the operand and the place |
| `ReplaceAllSubSeqs("x", "", "😀")`, `LongestCommonPrefix({"😀", "😁"})`: a result with half of a character beyond `U+FFFF` | A string with that half | `Unsupported`, which names the operator |
| `SetToSeqs(S)` and `AllSubSeqs(s)` with more than 16,777,216 elements | It runs out of memory, or counts wrong beyond 32 bits | `SetTooLarge` |
| `IsInjective(f)` for 32 or more values that do not all compare | The message names the first two that the sort of Java meets | The message names two others |
