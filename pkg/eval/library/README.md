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
